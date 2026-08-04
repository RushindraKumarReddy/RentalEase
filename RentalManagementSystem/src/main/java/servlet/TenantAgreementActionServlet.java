package servlet;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.itextpdf.text.Document;
import com.itextpdf.text.Font;
import com.itextpdf.text.PageSize;
import com.itextpdf.text.Paragraph;
import com.itextpdf.text.pdf.PdfWriter;

import db.DBConnection;


@WebServlet("/TenantAgreementActionServlet")
public class TenantAgreementActionServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws IOException {

        try {
        	String action = req.getParameter("action");
        	int requestId = Integer.parseInt(req.getParameter("request_id"));
        	Connection con = DBConnection.getConnection();

        	/* ================= TERMINATE ================= */
        	if ("TERMINATE".equals(action)) {

        	    PreparedStatement ps = con.prepareStatement(
        	        "UPDATE property_request SET " +
        	        "status = 'TERMINATED', " +
        	        "terminated_at = NOW() " +
        	        "WHERE request_id = ?"
        	    );
        	    ps.setInt(1, requestId);
        	    ps.executeUpdate();

        	    res.sendRedirect("myRequests.jsp");
        	    return;
        	}

        	/* ================= ACCEPT ================= */
        	if (!"ACCEPT".equals(action)) {
        	    res.sendRedirect("myRequests.jsp");
        	    return;
        	}

       

            // 🔹 FETCH AGREEMENT DETAILS
            PreparedStatement ps = con.prepareStatement(
                "SELECT a.*, p.title, p.location, t.name AS tenant_name, o.name AS owner_name " +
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

            // 📁 PATH
            String dirPath = getServletContext().getRealPath("/") + "agreements";
            File dir = new File(dirPath);
            if (!dir.exists()) dir.mkdirs();

            String finalPdfName = "agreement_" + requestId + "_signed.pdf";
            File pdfFile = new File(dir, finalPdfName);

            // 📄 CREATE FINAL SIGNED PDF
            Document doc = new Document(PageSize.A4);
            PdfWriter.getInstance(doc, new FileOutputStream(pdfFile));
            doc.open();

            Font title = new Font(Font.FontFamily.HELVETICA, 18, Font.BOLD);
            Font head = new Font(Font.FontFamily.HELVETICA, 12, Font.BOLD);
            Font text = new Font(Font.FontFamily.HELVETICA, 11);

            doc.add(new Paragraph("RENTAL AGREEMENT", title));
            doc.add(new Paragraph(" "));

            doc.add(new Paragraph("Owner: " + rs.getString("owner_name"), text));
            doc.add(new Paragraph("Tenant: " + rs.getString("tenant_name"), text));
            doc.add(new Paragraph(
                    "Property: " + rs.getString("title") + ", " + rs.getString("location"),
                    text
            ));
            doc.add(new Paragraph(" "));

            doc.add(new Paragraph("Agreement Details", head));
            doc.add(new Paragraph("Type: " + rs.getString("agreement_type"), text));
            doc.add(new Paragraph("Start Date: " + rs.getDate("start_date"), text));
            doc.add(new Paragraph("End Date: " + rs.getDate("end_date"), text));
       

            if ("RENT".equals(rs.getString("agreement_type"))) {
                doc.add(new Paragraph("Advance Amount: ₹" + rs.getDouble("advance_amount"), text));
                doc.add(new Paragraph(
                		
                        "Monthly Rent: ₹" + rs.getDouble("rent_amount"),
                        text
                ));
                
                doc.add(new Paragraph(
                        "Rent Due Day: " + rs.getInt("rent_due_day") + " of every month",
                        text
                ));
            } else {
                doc.add(new Paragraph(
                        "Lease Amount (Yearly): ₹" + rs.getDouble("advance_amount"),
                        text
                ));
            }

            doc.add(new Paragraph(" "));
            doc.add(new Paragraph("Terms & Conditions", head));
            doc.add(new Paragraph(rs.getString("terms"), text));
            doc.add(new Paragraph(" "));

            doc.add(new Paragraph("Signatures", head));
            doc.add(new Paragraph("Owner Signature: ✔ Accepted", text));
            doc.add(new Paragraph(
                    "Tenant Signature: ✔ Accepted on " + new java.util.Date(),
                    text
            ));

            doc.close();

            // 🗄 UPDATE STATUS
            PreparedStatement upd = con.prepareStatement(
                "UPDATE property_request SET " +
                "tenant_signed_at=NOW(), " +
                "agreement_file=?, " +
                "status='TENANT_ACCEPTED' " +
                "WHERE request_id=?"
            );
            upd.setString(1, finalPdfName);
            upd.setInt(2, requestId);
            upd.executeUpdate();

            res.sendRedirect("myRequests.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            res.sendRedirect("myRequests.jsp");
        }
    }
}
