package servlet;

import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.itextpdf.text.*;
import com.itextpdf.text.pdf.*;

import db.DBConnection;

@WebServlet("/TenantAgreementRenewalServlet")
public class TenantAgreementRenewalServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
    	
    	

        try {
            // 🔐 SESSION CHECK
            HttpSession session = req.getSession(false);
            if (session == null || session.getAttribute("tenant_id") == null) {
                res.sendRedirect("login.jsp");
                return;
            }
            

            int requestId = Integer.parseInt(req.getParameter("request_id"));

            Connection con = DBConnection.getConnection();

            // 1️⃣ GET NEXT VERSION NUMBER
            int versionNo = getNextVersion(con, requestId);

            // 2️⃣ FILE PATH
            String agreementDir =
                    getServletContext().getRealPath("/") + "agreements";

            File dir = new File(agreementDir);
            if (!dir.exists()) dir.mkdirs();

            String fileName =
                    "agreement_" + requestId + "_v" + versionNo + ".pdf";

            File pdfFile = new File(dir, fileName);

            // 3️⃣ GENERATE RENEWED PDF
            generateRenewalPdf(pdfFile, requestId);

            // 4️⃣ SAVE VERSION HISTORY
            PreparedStatement ps1 = con.prepareStatement(
                "INSERT INTO agreement_versions " +
                "(request_id, version_no, agreement_file, action_by, action_type) " +
                "VALUES (?,?,?,?,?)"
            );

            ps1.setInt(1, requestId);
            ps1.setInt(2, versionNo);
            ps1.setString(3, fileName);
            ps1.setString(4, "TENANT");
            ps1.setString(5, "RENEWED");
            ps1.executeUpdate();

            // 5️⃣ UPDATE MAIN REQUEST
            PreparedStatement ps2 = con.prepareStatement(
                "UPDATE property_request SET " +
                "agreement_file=?, " +
                "renewed_until=DATE_ADD(CURDATE(), INTERVAL 1 YEAR), " +
                "status='RENEWED' " +
                "WHERE request_id=?"
            );

            ps2.setString(1, fileName);
            ps2.setInt(2, requestId);
            ps2.executeUpdate();

            res.sendRedirect("myRequests.jsp");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // 🔢 GET NEXT VERSION NUMBER
    private int getNextVersion(Connection con, int requestId) throws Exception {
        PreparedStatement ps = con.prepareStatement(
            "SELECT IFNULL(MAX(version_no),0)+1 FROM agreement_versions WHERE request_id=?"
        );
        ps.setInt(1, requestId);
        ResultSet rs = ps.executeQuery();
        rs.next();
        return rs.getInt(1);
    }

    // 📄 PDF GENERATION (RENEWAL)
    private void generateRenewalPdf(File file, int requestId) throws Exception {

        Document doc = new Document(PageSize.A4);
        PdfWriter.getInstance(doc, new FileOutputStream(file));
        doc.open();

        Font title = new Font(Font.FontFamily.HELVETICA, 18, Font.BOLD);
        Font body = new Font(Font.FontFamily.HELVETICA, 12);
        Font highlight = new Font(Font.FontFamily.HELVETICA, 12, Font.BOLD, BaseColor.BLUE);

        doc.add(new Paragraph("RENTAL AGREEMENT – RENEWAL", title));
        doc.add(new Paragraph("-------------------------------------------------\n"));

        doc.add(new Paragraph("Request ID: " + requestId, body));
        doc.add(new Paragraph("Renewal Date: " + new java.util.Date(), body));
        doc.add(new Paragraph("\nAgreement Status: RENEWED", highlight));

        doc.add(new Paragraph("\nThis agreement has been renewed for an additional period of 1 year.",
                body));

        doc.add(new Paragraph("\nTenant Signature: ✔ CONFIRMED", highlight));
        doc.add(new Paragraph("Owner Signature: ⏳ PENDING", body));

        doc.close();
    }
}

