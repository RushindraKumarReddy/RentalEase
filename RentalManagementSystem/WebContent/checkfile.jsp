<%@ page import="java.io.*" %>
<%@ page import="java.nio.file.*" %>
<%@ page import="javax.servlet.http.*" %>

<%@ page import="org.apache.pdfbox.pdmodel.PDDocument" %>
<%@ page import="org.apache.pdfbox.text.PDFTextStripper" %>

<%@ page import="software.amazon.awssdk.auth.credentials.AwsBasicCredentials" %>
<%@ page import="software.amazon.awssdk.auth.credentials.StaticCredentialsProvider" %>
<%@ page import="software.amazon.awssdk.regions.Region" %>
<%@ page import="software.amazon.awssdk.services.s3.S3Client" %>
<%@ page import="software.amazon.awssdk.services.s3.S3Configuration" %>
<%@ page import="software.amazon.awssdk.services.s3.model.GetObjectRequest" %>

<%@ page contentType="text/html;charset=UTF-8" %>

<%
    /* ==========================
       1. Save Uploaded PDF
       ========================== */
    String uploadPath = application.getRealPath("/") + "uploads";
    new File(uploadPath).mkdirs();

    Part filePart = request.getPart("file");
    String fileName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
    File uploadedFile = new File(uploadPath, fileName);

    try (InputStream in = filePart.getInputStream();
         FileOutputStream fos = new FileOutputStream(uploadedFile)) {

        byte[] buffer = new byte[1024];
        int len;
        while ((len = in.read(buffer)) != -1) {
            fos.write(buffer, 0, len);
        }
    }

    /* ==========================
       2. Filebase S3 Client
       ========================== */
    S3Client s3 = S3Client.builder()
        .endpointOverride(new java.net.URI("https://s3.filebase.com"))
        .credentialsProvider(
            StaticCredentialsProvider.create(
                AwsBasicCredentials.create(
                    "876CDEC5E046E1D84236",
                    "4NC65morpDHnpv9J5nH4sAE2JG98EIsklkmMrTaj"
                )
            )
        )
        .region(Region.US_EAST_1)
        .serviceConfiguration(
            S3Configuration.builder()
                .pathStyleAccessEnabled(true)
                .build()
        )
        .build();

    /* ==========================
       3. Download PDF from Filebase
       ========================== */
    Path cloudPdfPath = Paths.get(System.getProperty("java.io.tmpdir"), "agreement.pdf");

    s3.getObject(
        GetObjectRequest.builder()
            .bucket("rental")
            .key("agreement.pdf")
            .build(),
        cloudPdfPath
    );

    File cloudPdf = cloudPdfPath.toFile();

    /* ==========================
       4. Compare PDFs
       ========================== */
    String uploadedText = extractText(uploadedFile);
    String cloudText = extractText(cloudPdf);

    boolean match = uploadedText.equalsIgnoreCase(cloudText);

    request.setAttribute("result",
        match ? "✅ PDF MATCHED SUCCESSFULLY" : "❌ PDF DOES NOT MATCH"
    );
%>

<%! 
    public String extractText(File pdf) throws Exception {
        try (PDDocument doc = PDDocument.load(pdf)) {
            PDFTextStripper stripper = new PDFTextStripper();
            return stripper.getText(doc).trim();
        }
    }
%>

<jsp:forward page="upload.jsp" />
