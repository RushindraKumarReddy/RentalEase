package servlet;

import java.io.File;
import java.io.FileInputStream;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.model.ObjectMetadata;

import blockchain.BlockchainService;
import db.DBConnection;
import util.AgreementGenerator;
import util.FilebaseConfig;

@WebServlet("/TenantAgreementTerminateServlet")
public class TenantAgreementTerminateServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse res) {

        Connection con = null;

        try {
            HttpSession session = req.getSession(false);
            if (session == null || session.getAttribute("tenant_id") == null) {
                res.sendRedirect("login.jsp");
                return;
            }

            int tenantId = (Integer) session.getAttribute("tenant_id");
            int agreementId = Integer.parseInt(req.getParameter("agreement_id"));

            con = DBConnection.getConnection();

            /* ================= 1️⃣ FETCH AGREEMENT DATA ================= */

            PreparedStatement ps = con.prepareStatement(
                "SELECT a.*, p.title, p.location, " +
                "t.name AS tenant_name, o.name AS owner_name " +
                "FROM agreement a " +
                "JOIN properties p ON a.property_id=p.property_id " +
                "JOIN tenant t ON a.tenant_id=t.tenant_id " +
                "JOIN owner o ON a.owner_id=o.owner_id " +
                "WHERE a.agreement_id=? AND a.tenant_id=? AND a.status='ACTIVE'"
            );

            ps.setInt(1, agreementId);
            ps.setInt(2, tenantId);

            ResultSet rs = ps.executeQuery();

            if (!rs.next()) {
                res.sendRedirect("tenantDashboard.jsp?msg=invalid_agreement");
                return;
            }

            int requestId = rs.getInt("request_id");

            /* ================= 2️⃣ GENERATE TERMINATION PDF LOCALLY ================= */

            String folder = getServletContext().getRealPath("/") + "agreements";
            new File(folder).mkdirs();

            String pdfFile = "agreement_" + requestId + "_terminated.pdf";
            String pdfFullPath = folder + File.separator + pdfFile;

            AgreementGenerator.generateTerminationAgreement(pdfFullPath, rs);

            /* ================= 3️⃣ UPLOAD PDF TO FILEBASE ================= */

            AmazonS3 s3 = FilebaseConfig.getClient();

            File pdf = new File(pdfFullPath);
            InputStream inputStream = new FileInputStream(pdf);

            ObjectMetadata meta = new ObjectMetadata();
            meta.setContentType("application/pdf");
            meta.setContentLength(pdf.length());

            String fileKey = "agreements/" + pdfFile;
            String bucket = "rental-agreement";

            s3.putObject(bucket, fileKey, inputStream, meta);

            String fileUrl =
                "https://s3.filebase.com/rental-agreements/" + fileKey;

            /* ================= 4️⃣ GET FILEBASE CID ================= */

            ObjectMetadata uploadedMeta =
                s3.getObjectMetadata(bucket, fileKey);

            String cid = uploadedMeta.getETag(); // IPFS CID

            /* ================= 5️⃣ STORE TERMINATION ON GANACHE ================= */

            String txHash = BlockchainService.storeTermination(
                rs.getString("tenant_name"),
                rs.getString("owner_name"),
                cid
            );

            /* ================= 6️⃣ UPDATE MYSQL ================= */

            PreparedStatement ps2 = con.prepareStatement(
                "UPDATE agreement SET " +
                "status='TERMINATED', " +
                "terminated_at=NOW() " +
                "WHERE agreement_id=?"
            );
            ps2.setInt(1, agreementId);
            ps2.executeUpdate();

            PreparedStatement ps3 = con.prepareStatement(
                "UPDATE property_request SET " +
                "status='TERMINATED', " +
                "agreement_file=?, " +
                "agreement_cid=?, " +
                "blockchain_tx=?, " +
                "agreement_file1=? " +
                "WHERE request_id=?"
            );

            ps3.setString(1, pdfFile);
            ps3.setString(2, cid);
            ps3.setString(3, txHash);
            ps3.setString(4, fileUrl);
            ps3.setInt(5, requestId);

            ps3.executeUpdate();

            res.sendRedirect("tenantDashboard.jsp?agreement=terminated");

        } catch (Exception e) {
            e.printStackTrace();
            try {
                res.sendRedirect("error.jsp");
            } catch (Exception ignored) {}
        } finally {
            try {
                if (con != null) con.close();
            } catch (Exception ignored) {}
        }
    }
}
