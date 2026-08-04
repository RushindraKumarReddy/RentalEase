package servlet;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.HashMap;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;

import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.text.PDFTextStripper;

import com.amazonaws.services.s3.AmazonS3;
import com.amazonaws.services.s3.model.S3Object;

import util.FilebaseConfig;

@WebServlet("/CheckOwnerAgreementPDFServlet")
@MultipartConfig
public class CheckOwnerAgreementPDFServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Part filePart = request.getPart("file");
        String filename=request.getParameter("filename");

        // Save uploaded PDF
        File uploadedPdf = File.createTempFile("uploaded_", ".pdf");
        try (InputStream in = filePart.getInputStream();
             FileOutputStream out = new FileOutputStream(uploadedPdf)) {

            byte[] buffer = new byte[1024];
            int len;
            while ((len = in.read(buffer)) != -1) {
                out.write(buffer, 0, len);
            }
        }

        // Download agreement PDF from Filebase
        File cloudPdf = File.createTempFile("agreement_", ".pdf");

        AmazonS3 s3 = FilebaseConfig.getClient(); // helper class
        S3Object s3Object = s3.getObject(
                "rental-agreement",
                "agreements/"+filename   // OR fetch using agreement_id from DB
        );

        try (InputStream in = s3Object.getObjectContent();
             FileOutputStream out = new FileOutputStream(cloudPdf)) {

            byte[] buffer = new byte[1024];
            int len;
            while ((len = in.read(buffer)) != -1) {
                out.write(buffer, 0, len);
            }
        }

        // Compare PDFs
        boolean match = extractText(uploadedPdf)
                .equalsIgnoreCase(extractText(cloudPdf));

        String result = match ? "Verified": "Mismatch";

        int agreementId = Integer.parseInt(request.getParameter("agreementId"));

        Map<Integer, String> verificationResults =(Map<Integer, String>) request.getSession().getAttribute("verificationResults");

        if (verificationResults == null) {
            verificationResults = new HashMap<>();
        }

        verificationResults.put(agreementId, result);

        // store back in session
        request.getSession().setAttribute("verificationResults", verificationResults);

        

        request.getRequestDispatcher("ownerAgreementList.jsp")
               .forward(request, response);
    }

    private String extractText(File pdf) throws IOException {
        try (PDDocument doc = PDDocument.load(pdf)) {
            return new PDFTextStripper().getText(doc).trim();
        }
    }
}
