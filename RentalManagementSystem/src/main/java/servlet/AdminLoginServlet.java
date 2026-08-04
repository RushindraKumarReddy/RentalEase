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

@WebServlet("/AdminLoginServlet")
public class AdminLoginServlet extends HttpServlet {
protected void doPost(HttpServletRequest req, HttpServletResponse res)
throws IOException {

    try {
        Connection con = DBConnection.getConnection();
        PreparedStatement ps = con.prepareStatement(
          "SELECT * FROM admin WHERE email=? AND password=?");

        ps.setString(1, req.getParameter("email"));
        ps.setString(2, req.getParameter("password"));

        ResultSet rs = ps.executeQuery();
     
        if (rs.next()) {
        	int adminId= rs.getInt("admin_id");
            HttpSession session = req.getSession();
            session.setAttribute("role", "ADMIN");
            session.setAttribute("admin", adminId);

            
            res.sendRedirect("adminDashboard.jsp");
        } else {
            res.sendRedirect("adminLogin.jsp?error=1");
        }

    } catch (Exception e) {
        e.printStackTrace();
    }
}
}
