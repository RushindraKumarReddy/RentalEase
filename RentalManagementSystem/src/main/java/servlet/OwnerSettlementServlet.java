package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import db.DBConnection;

@WebServlet("/OwnerSettlementServlet")
public class OwnerSettlementServlet extends HttpServlet {

protected void doPost(HttpServletRequest req, HttpServletResponse resp)
        throws IOException {

    int agreementId = Integer.parseInt(req.getParameter("agreement_id"));
    double amount = Double.parseDouble(req.getParameter("amount"));

    Connection con = null;

    try {
        con = DBConnection.getConnection();
        con.setAutoCommit(false);

        // Get request_id
        PreparedStatement ag = con.prepareStatement(
            "SELECT request_id FROM agreement WHERE agreement_id=?"
        );
        ag.setInt(1, agreementId);
        ResultSet rs = ag.executeQuery();
        rs.next();
        int requestId = rs.getInt(1);

        // Insert REFUND
        PreparedStatement ps = con.prepareStatement(
            "INSERT INTO payments (agreement_id, request_id, amount, payment_for) " +
            "VALUES (?, ?, ?, 'REFUND')"
        );
        ps.setInt(1, agreementId);
        ps.setInt(2, requestId);
        ps.setDouble(3, amount);
        ps.executeUpdate();

        // Update agreement
        PreparedStatement ps2 = con.prepareStatement(
            "UPDATE agreement SET status='TERMINATED', " +
            "terminated_at=NOW(), refundable_advance=? WHERE agreement_id=?"
        );
        ps2.setDouble(1, amount);
        ps2.setInt(2, agreementId);
        ps2.executeUpdate();

        // Update property_request
        PreparedStatement ps3 = con.prepareStatement(
            "UPDATE property_request SET status='SETTLEMENT_PAID', settlement_amount=? " +
            "WHERE request_id=?"
        );
        ps3.setDouble(1, amount);
        ps3.setInt(2, requestId);
        ps3.executeUpdate();

        con.commit();
        resp.sendRedirect("ownerDashboard.jsp?msg=settlement_completed");

    } catch (Exception e) {
        e.printStackTrace();
        try { if (con != null) con.rollback(); } catch (Exception ex) {}
        resp.sendRedirect("error.jsp");
    }
}
}
