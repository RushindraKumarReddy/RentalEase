package servlet;

import java.io.File;
import java.io.FileOutputStream;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import com.itextpdf.text.*;
import com.itextpdf.text.pdf.*;

import db.DBConnection;

@WebServlet("/AcceptRejectServlet")
public class AcceptRejectServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException {

        try {
            int requestId = Integer.parseInt(request.getParameter("request_id"));
            String action = request.getParameter("action");

            Connection con = DBConnection.getConnection();

            // ❌ REJECT
            if ("REJECT".equals(action)) {
                PreparedStatement ps = con.prepareStatement(
                    "UPDATE property_request SET status='REJECTED' WHERE request_id=?"
                );
                ps.setInt(1, requestId);
                ps.executeUpdate();

                response.sendRedirect("ownerRequests.jsp");
                return;
            }

            // ✅ ACCEPT → GENERATE PDF
            String fileName = "agreement_" + requestId + ".pdf";

            String agreementDir = getServletContext()
                    .getRealPath("/") + "agreements";

            File dir = new File(agreementDir);
            if (!dir.exists()) dir.mkdirs();

            String filePath = agreementDir + File.separator + fileName;

            // 📄 CREATE PDF
            Document document = new Document();
            PdfWriter.getInstance(document, new FileOutputStream(filePath));

            document.open();

            Font titleFont = new Font(Font.FontFamily.HELVETICA, 18, Font.BOLD);
            Font normalFont = new Font(Font.FontFamily.HELVETICA, 12);

            document.add(new Paragraph("RENTAL AGREEMENT", titleFont));
            document.add(new Paragraph(" "));
            document.add(new Paragraph("Request ID: " + requestId, normalFont));
            document.add(new Paragraph(" "));
            document.add(new Paragraph("This agreement is generated after owner acceptance.", normalFont));
            document.add(new Paragraph(" "));
            document.add(new Paragraph("Tenant Signature: PENDING", normalFont));
            document.add(new Paragraph("Owner Signature: PENDING", normalFont));
            document.add(new Paragraph(" "));
            document.add(new Paragraph("Date: " + new java.util.Date(), normalFont));

            document.close();

            // 🗄 UPDATE DATABASE
            PreparedStatement ps = con.prepareStatement(
                "UPDATE property_request " +
                "SET status='OWNER_ACCEPTED', agreement_file=? " +
                "WHERE request_id=?"
            );

            ps.setString(1, fileName);
            ps.setInt(2, requestId);
            ps.executeUpdate();

            response.sendRedirect("ownerRequests.jsp");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
