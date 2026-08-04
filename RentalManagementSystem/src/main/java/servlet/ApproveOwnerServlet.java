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

@WebServlet("/ApproveOwnerServlet")
public class ApproveOwnerServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            int id = Integer.parseInt(request.getParameter("id"));

            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(
                "UPDATE owner SET status='APPROVED' WHERE owner_id=?");

            ps.setInt(1, id);
            ps.executeUpdate();

            response.sendRedirect("viewOwners.jsp");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
