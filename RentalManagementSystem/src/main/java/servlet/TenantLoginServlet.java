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

@WebServlet("/TenantLoginServlet")
public class TenantLoginServlet extends HttpServlet {
protected void doPost(HttpServletRequest req, HttpServletResponse res)
throws IOException {

    try {
        Connection con = DBConnection.getConnection();
        PreparedStatement ps = con.prepareStatement(
          "SELECT * FROM tenant WHERE email=? AND password=?");

        ps.setString(1, req.getParameter("email"));
        ps.setString(2, req.getParameter("password"));

        ResultSet rs = ps.executeQuery();
          
        if (rs.next()) {
        	int tenantId= rs.getInt("tenant_id");
            String tenantName= rs.getString("name");

            HttpSession session = req.getSession();
            session.setAttribute("role", "TENANT");
    
            session.setAttribute("tenant_id", tenantId);
            session.setAttribute("name",tenantName );
            res.sendRedirect("tenantDashboard.jsp");
        } else {
            res.sendRedirect("tenantlogin.jsp?error=1");
        }

    } catch (Exception e) {
        e.printStackTrace();
    }
}
}
