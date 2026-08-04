package servlet;

import java.io.File;
import java.io.FileInputStream;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.model.ObjectMetadata;

import blockchain.BlockchainService;
import db.DBConnection;
import util.AgreementGenerator;
import util.FilebaseConfig;

@WebServlet("/SignAgreementServlet")
public class SignAgreementServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse res) {

        Connection con = null;

        try {
            int requestId = Integer.parseInt(req.getParameter("request_id"));
            con = DBConnection.getConnection();

            /* ================= 1️⃣ FETCH AGREEMENT DATA ================= */

            PreparedStatement ps = con.prepareStatement(
                "SELECT a.*, p.title, p.location, " +
                "t.name AS tenant_name, o.name AS owner_name " +
                "FROM agreement a " +
                "JOIN properties p ON a.property_id=p.property_id " +
                "JOIN tenant t ON a.tenant_id=t.tenant_id " +
                "JOIN owner o ON a.owner_id=o.owner_id " +
                "WHERE a.request_id=?"
            );
            ps.setInt(1, requestId);
            ResultSet rs = ps.executeQuery();

            if (!rs.next()) {
                res.sendRedirect("myRequests.jsp");
                return;
            }

            /* ================= 2️⃣ GENERATE SIGNED PDF LOCALLY ================= */

            String folder = getServletContext().getRealPath("/") + "agreements";
            new File(folder).mkdirs();

            String pdfFile = "agreement_" + requestId + "_signed.pdf";
            String pdfFullPath = folder + File.separator + pdfFile;

            AgreementGenerator.generateFinalAgreement(pdfFullPath, rs);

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

            
            /* ================= 4️⃣ GET FILEBASE CID ================= */

            ObjectMetadata uploadedMeta =
                s3.getObjectMetadata(bucket, fileKey); 


            String cid = uploadedMeta.getUserMetadata().get("cid");
            System.out.println("IPFS CID: " + cid);

			/* ================= 5️⃣ BUILD IPFS GATEWAY URL ================= */
			
			String gatewayUrl = "https://ipfs.filebase.io/ipfs/" + cid;

            /* ================= 5️⃣ STORE CID ON GANACHE ================= */

            String txHash = BlockchainService.storeAgreement(
                rs.getString("tenant_name"),
                rs.getString("owner_name"),
                cid
            );

            /* ================= 6️⃣ UPDATE MYSQL ================= */

            PreparedStatement ps2 = con.prepareStatement(
                "UPDATE property_request SET " +
                "status='COMPLETED', " +
                "agreement_file=?, " +
                "agreement_cid=?, " +
                "blockchain_tx=?, " +
                "agreement_file1=?, " +
                "owner_signed_at=NOW() " +
                "WHERE request_id=?"
            );

            ps2.setString(1, pdfFile);
            ps2.setString(2, cid);
            ps2.setString(3, txHash);
            ps2.setString(4, gatewayUrl);
            ps2.setInt(5, requestId);
          
            ps2.executeUpdate();

            res.sendRedirect("ownerDashboard.jsp?agreement=signed");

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
