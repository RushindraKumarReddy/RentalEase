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

@WebServlet("/GenerateRentServlet")
public class GenerateRentServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        int ownerId = (Integer) req.getSession().getAttribute("owner_id");

        try (Connection con = DBConnection.getConnection()) {

            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO payments (request_id, agreement_id, tenant_id, amount, billing_month, payment_for, payment_status) " +
                "SELECT pr.request_id ,a.agreement_id, a.tenant_id, a.rent_amount, DATE_FORMAT(CURDATE(), '%Y-%m-01'), 'RENT', 'NOT PAID' " +
                "FROM agreement a " +
                "JOIN property_request pr ON a.request_id = pr.request_id " +
                "WHERE pr.owner_id = ? AND a.status = 'ACTIVE' AND a.agreement_type='RENT' " +
                "AND NOT EXISTS ( " +
                " SELECT 1 FROM payments p " +
                " WHERE p.agreement_id = a.agreement_id " +
                " AND p.payment_for = 'RENT' " +
                " AND p.billing_month = DATE_FORMAT(CURDATE(), '%Y-%m-01'))"
            );

            ps.setInt(1, ownerId);
            ps.executeUpdate();

            res.sendRedirect("ownerDashboard.jsp?rent=generated");

        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}
