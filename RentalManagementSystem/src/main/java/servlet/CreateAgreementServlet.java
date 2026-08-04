package servlet;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.itextpdf.text.Document;
import com.itextpdf.text.Font;
import com.itextpdf.text.FontFactory;
import com.itextpdf.text.Paragraph;
import com.itextpdf.text.pdf.PdfWriter;

import db.DBConnection;

@WebServlet("/CreateAgreementServlet")
public class CreateAgreementServlet extends HttpServlet {
	protected void doPost(HttpServletRequest req, HttpServletResponse res)
	        throws IOException {

	    int requestId = Integer.parseInt(req.getParameter("request_id"));
	    String type = req.getParameter("agreement_type");
       
	    double advanceAmount = Double.parseDouble(req.getParameter("advance_amount"));
	  
         
	    String terms = req.getParameter("terms");

	    Connection con = DBConnection.getConnection();

	    try {
	        // 🔹 FETCH IDs FROM property_request
	        PreparedStatement ps0 = con.prepareStatement(
	            "SELECT tenant_id, owner_id, property_id FROM property_request WHERE request_id=?"
	        );
	        ps0.setInt(1, requestId);
	        ResultSet rs0 = ps0.executeQuery();
	        rs0.next();

	        int tenantId = rs0.getInt("tenant_id");
	        int ownerId = rs0.getInt("owner_id");
	        int propertyId = rs0.getInt("property_id");

	        double rentAmount = 0;
	        double leaseAmount = 0;

	        if ("RENT".equalsIgnoreCase(type)) {
	            rentAmount = Double.parseDouble(req.getParameter("rent_amount"));
	        } else {
	            leaseAmount = Double.parseDouble(req.getParameter("lease_amount"));
	        }

	        PreparedStatement ps = con.prepareStatement(
	            "INSERT INTO agreement " +
	            "(request_id, tenant_id, owner_id, property_id, agreement_type, " +
	            "start_date, end_date, rent_due_day, rent_amount, lease_amount, " +
	            "advance_amount, refundable_advance, terms,status) " +
	            "VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)"
	        );

	        ps.setInt(1, requestId);
	        ps.setInt(2, tenantId);
	        ps.setInt(3, ownerId);
	        ps.setInt(4, propertyId);
	        ps.setString(5, type);
	        ps.setDate(6, Date.valueOf(req.getParameter("start_date")));
	        ps.setDate(7, Date.valueOf(req.getParameter("end_date")));
	        ps.setInt(8, 5);
	        ps.setDouble(9, rentAmount);
	        ps.setDouble(10, leaseAmount);
	        ps.setDouble(11, advanceAmount);
	        ps.setDouble(12, advanceAmount);
	        ps.setString(13, terms);
	       if("RENT".equalsIgnoreCase(type)) {
	        ps.setString(14,"ADVANCE");
	       }else {
	        ps.setString(14,"PAYMENT_DUE"); 
	       }
	       
	        ps.executeUpdate();

	        // 🔹 GENERATE AGREEMENT PDF
	        generateAgreementPDF(con, requestId, req);

	        // 🔹 UPDATE STATUS
	        PreparedStatement upd = con.prepareStatement(
	            "UPDATE property_request SET status='OWNER_ACCEPTED' WHERE request_id=?"
	        );
	        upd.setInt(1, requestId);
	        upd.executeUpdate();

	        res.sendRedirect("ownerDashboard.jsp");

	    } catch (Exception e) {
	        e.printStackTrace();
	    }
	}
	private void generateAgreementPDF(Connection con, int requestId, HttpServletRequest req) throws Exception {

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
	    rs.next();

	    String fileName = "agreement_" + requestId + ".pdf";
	    String dirPath = getServletContext().getRealPath("/") + "agreements";
	    File dir = new File(dirPath);
         if (!dir.exists()) dir.mkdirs();

	    String filePath = dirPath + File.separator + fileName;
System.out.print(filePath);
	    Document doc = new Document();
	    PdfWriter.getInstance(doc, new FileOutputStream(filePath));
	    doc.open();

	    Font title = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 18);
	    Font head = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12);
	    Font text = FontFactory.getFont(FontFactory.HELVETICA, 11);

	    // 🔷 HEADER
	    doc.add(new Paragraph("RENTAL AGREEMENT", title));
	    doc.add(new Paragraph(" "));
	    doc.add(new Paragraph("This Agreement is made between:", text));
	    doc.add(new Paragraph("Owner: " + rs.getString("owner_name"), text));
	    doc.add(new Paragraph("Tenant: " + rs.getString("tenant_name"), text));
	    doc.add(new Paragraph("Property: " + rs.getString("title") + ", " + rs.getString("location"), text));
	    doc.add(new Paragraph(" "));

	    // 🔷 AGREEMENT DETAILS
	    doc.add(new Paragraph("Agreement Details", head));
	    doc.add(new Paragraph("Agreement Type: " + rs.getString("agreement_type"), text));
	    doc.add(new Paragraph("Start Date: " + rs.getDate("start_date"), text));
	    doc.add(new Paragraph("End Date: " + rs.getDate("end_date"), text));
	   

	    if ("RENT".equals(rs.getString("agreement_type"))) {
	    	 doc.add(new Paragraph("Advance Amount: ₹" + rs.getDouble("advance_amount"), text));
	        doc.add(new Paragraph("Rent Amount (Monthly): ₹" + rs.getDouble("rent_amount"), text));
	        doc.add(new Paragraph("Rent Due Day: " + rs.getInt("rent_due_day") + " of every month", text));
	        doc.add(new Paragraph("Payment Type: Monthly Rent", text));
	    } else {
	    	
	        doc.add(new Paragraph("Lease Amount (Yearly): ₹" + rs.getDouble("lease_amount"), text));
	        doc.add(new Paragraph("Payment Type: One-time Annual Lease", text));
	    }

	    doc.add(new Paragraph(" "));

	    // 🔷 TERMS
	    doc.add(new Paragraph("Terms & Conditions", head));
	    doc.add(new Paragraph(rs.getString("terms"), text));
	    doc.add(new Paragraph(" "));

	    // 🔷 SIGNATURES
	    doc.add(new Paragraph("Signatures", head));
	    doc.add(new Paragraph("Owner Signature: ✔ Accepted", text));
	    doc.add(new Paragraph("Tenant Signature: ________", text));
	    doc.add(new Paragraph(" "));
	    doc.add(new Paragraph("Generated On: " + new java.util.Date(), text));

	    doc.close();

	    // 🔷 SAVE FILE NAME
	    PreparedStatement upd = con.prepareStatement(
	        "UPDATE property_request SET agreement_file=?, status='OWNER_ACCEPTED' WHERE request_id=?"
	    );
	    upd.setString(1, fileName);
	    upd.setInt(2, requestId);
	    upd.executeUpdate();
	}



}
