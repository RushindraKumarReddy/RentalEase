package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import db.DBConnection;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String role = request.getParameter("role");

        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = null;

            if ("admin".equals(role)) {
                ps = con.prepareStatement(
                    "SELECT * FROM admin WHERE email=? AND password=?");
            } 
            else if ("tenant".equals(role)) {
                ps = con.prepareStatement(
                    "SELECT * FROM tenant WHERE email=? AND password=?");
            } 
            else if ("owner".equals(role)) {
                ps = con.prepareStatement(
                    "SELECT * FROM owner WHERE email=? AND password=? AND status='APPROVED'");
            }

            ps.setString(1, email);
            ps.setString(2, password);

            ResultSet rs = ps.executeQuery();

            if (rs.next()) {

                HttpSession session = request.getSession();
                session.setAttribute("user", email);
                session.setAttribute("role", role);

                if ("admin".equals(role)) {

                    session.setAttribute("admin_id", rs.getInt("admin_id"));
                    response.sendRedirect("adminDashboard.jsp");
                    return;

                } 
                else if ("tenant".equals(role)) {

                    session.setAttribute("tenant_id", rs.getInt("tenant_id"));
                    response.sendRedirect("tenantDashboard.jsp");
                    return;

                } 
                else if ("owner".equals(role)) {

                    session.setAttribute("owner_id", rs.getInt("owner_id"));
                    response.sendRedirect("ownerDashboard.jsp");
                    return;
                }

            } else {
                response.sendRedirect("login.jsp?error=invalid");
                return;
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
