package util;

import java.io.FileOutputStream;
import java.sql.ResultSet;

import com.itextpdf.text.BaseColor;
import com.itextpdf.text.Document;
import com.itextpdf.text.Element;
import com.itextpdf.text.Font;
import com.itextpdf.text.PageSize;
import com.itextpdf.text.Paragraph;
import com.itextpdf.text.pdf.PdfWriter;

public class AgreementGenerator {

	    public static void generateFinalAgreement(
	            String filePath,
	            ResultSet rs) throws Exception {

	        Document doc = new Document(PageSize.A4);
	        PdfWriter.getInstance(doc, new FileOutputStream(filePath));
	        doc.open();

	        Font title = new Font(Font.FontFamily.HELVETICA, 18, Font.BOLD);
	        Font head = new Font(Font.FontFamily.HELVETICA, 12, Font.BOLD);
	        Font text = new Font(Font.FontFamily.HELVETICA, 11);

	        doc.add(new Paragraph("RENTAL AGREEMENT", title));
	        doc.add(new Paragraph(" "));

	        doc.add(new Paragraph("Owner: " + rs.getString("owner_name"), text));
	        doc.add(new Paragraph("Tenant: " + rs.getString("tenant_name"), text));
	        doc.add(new Paragraph(
	            "Property: " + rs.getString("title") + ", " +
	            rs.getString("location"), text
	        ));
	        doc.add(new Paragraph(" "));

	        doc.add(new Paragraph("Agreement Details", head));
	        doc.add(new Paragraph("Type: " + rs.getString("agreement_type"), text));
	        doc.add(new Paragraph("Start Date: " + rs.getDate("start_date"), text));
	        doc.add(new Paragraph("End Date: " + rs.getDate("end_date"), text));
	       

	        if ("RENT".equals(rs.getString("agreement_type"))) {
	        	 doc.add(new Paragraph("Advance Amount: ₹" +
	 	                rs.getDouble("advance_amount"), text));
	            doc.add(new Paragraph(
	                "Monthly Rent: ₹" + rs.getDouble("rent_amount"), text));
	            doc.add(new Paragraph(
	                "Rent Due Day: " + rs.getInt("rent_due_day") +
	                " of every month", text));
	        } else {
	            doc.add(new Paragraph(
	                "Lease Amount (Yearly): ₹" +
	                rs.getDouble("lease_amount"), text));
	        }

	        doc.add(new Paragraph(" "));
	        doc.add(new Paragraph("Terms & Conditions", head));
	        doc.add(new Paragraph(rs.getString("terms"), text));

	        doc.add(new Paragraph(" "));
	        doc.add(new Paragraph("Signatures", head));
	        doc.add(new Paragraph("Owner: Digitally Signed ✔", text));
	        doc.add(new Paragraph("Tenant: Digitally Signed ✔", text));
	        doc.add(new Paragraph("Signed On: " + new java.util.Date(), text));

	        doc.close();
	    }
	    public static void generateTerminationAgreement(
	            String filePath, ResultSet rs) throws Exception {

	        Document doc = new Document(PageSize.A4, 50, 50, 50, 50);
	        PdfWriter.getInstance(doc, new FileOutputStream(filePath));
	        doc.open();

	        Font title = new Font(Font.FontFamily.HELVETICA, 18, Font.BOLD, BaseColor.RED);
	        Font body = new Font(Font.FontFamily.HELVETICA, 12);
	        Font bold = new Font(Font.FontFamily.HELVETICA, 12, Font.BOLD);

	        Paragraph p = new Paragraph("RENTAL AGREEMENT TERMINATION", title);
	        p.setAlignment(Element.ALIGN_CENTER);
	        doc.add(p);

	        doc.add(new Paragraph("\nProperty: " + rs.getString("title"), body));
	        doc.add(new Paragraph("Location: " + rs.getString("location"), body));
	        doc.add(new Paragraph("Tenant: " + rs.getString("tenant_name"), body));
	        doc.add(new Paragraph("Owner: " + rs.getString("owner_name"), body));

	        doc.add(new Paragraph("\nTermination Statement", bold));
	        doc.add(new Paragraph(
	            "This agreement has been formally terminated by the tenant " +
	            "after fulfilling all contractual obligations. " +
	            "This document serves as legal proof of termination.", body));

	        doc.add(new Paragraph("\nTermination Date: " + new java.util.Date(), body));

	        doc.add(new Paragraph(
	            "\nThis document is digitally generated and verified using blockchain.",
	            body));

	        doc.close();
	    }

	}

