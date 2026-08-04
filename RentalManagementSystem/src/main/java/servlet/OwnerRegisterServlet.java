package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import db.DBConnection;

@WebServlet("/OwnerRegisterServlet")
public class OwnerRegisterServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            Connection con = DBConnection.getConnection();

            String sql = "INSERT INTO owner(name,email,password,phone,property_address,status,aadhar_number) VALUES (?,?,?,?,?,?,?)";
            PreparedStatement ps = con.prepareStatement(sql);

            ps.setString(1, request.getParameter("name"));
            ps.setString(2, request.getParameter("email"));
            ps.setString(3, request.getParameter("password"));
            ps.setString(4, request.getParameter("phone"));
            ps.setString(5, request.getParameter("Address"));
            ps.setString(6, "PENDING");
            ps.setString(7,request.getParameter("aadhar"));

            ps.executeUpdate();

            response.sendRedirect("ownerlogin.jsp");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
