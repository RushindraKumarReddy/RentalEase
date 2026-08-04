package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import db.DBConnection;

@WebServlet("/OwnerLoginServlet")
public class OwnerLoginServlet extends HttpServlet {
protected void doPost(HttpServletRequest req, HttpServletResponse res)
throws IOException {

    try {
        Connection con = DBConnection.getConnection();
        PreparedStatement ps = con.prepareStatement(
          "SELECT * FROM owner WHERE email=? AND password=? AND status='APPROVED'");

        ps.setString(1, req.getParameter("email"));
        ps.setString(2, req.getParameter("password"));

        ResultSet rs = ps.executeQuery();
        
        if (rs.next()) {
        	int ownerI= rs.getInt("owner_id");
            String ownerName= rs.getString("name");
            
            HttpSession session = req.getSession();
            session.setAttribute("role", "OWNER");
         

            session.setAttribute("owner_id", ownerI);
            session.setAttribute("name", ownerName);
            res.sendRedirect("ownerDashboard.jsp");
        } else {
            res.sendRedirect("ownerLogin.jsp?error=notApproved");
        }

    } catch (Exception e) {
        e.printStackTrace();
    }
}
}
