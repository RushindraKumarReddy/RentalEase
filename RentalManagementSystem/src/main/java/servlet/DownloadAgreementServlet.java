package servlet;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/DownloadAgreementServlet")
public class DownloadAgreementServlet extends HttpServlet {

protected void doGet(HttpServletRequest req, HttpServletResponse res)
        throws IOException {

    int agreementId = Integer.parseInt(req.getParameter("agreement_id"));

    try {
        Connection con = DriverManager.getConnection(
         "jdbc:mysql://localhost:3306/rental_management","root","root");

        PreparedStatement ps = con.prepareStatement(
         "SELECT pdf_file FROM agreement WHERE agreement_id=?");
        ps.setInt(1, agreementId);
        ResultSet rs = ps.executeQuery();

        if(rs.next()){
            String fileName = rs.getString("pdf_file");

            String path = getServletContext()
              .getRealPath("/agreements/" + fileName);

            File file = new File(path);
            res.setContentType("application/pdf");
            res.setHeader("Content-Disposition",
             "attachment; filename="+file.getName());

            Files.copy(file.toPath(), res.getOutputStream());
        }
    } catch(Exception e){
        e.printStackTrace();
    }
}
}
