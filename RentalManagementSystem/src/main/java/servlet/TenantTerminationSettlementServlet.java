package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import db.DBConnection;

@WebServlet("/TenantTerminationSettlementServlet")
public class TenantTerminationSettlementServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        int requestId = Integer.parseInt(req.getParameter("request_id"));
        int agreementId = Integer.parseInt(req.getParameter("agreement_id")); // ✅ FIX
        double amount = Double.parseDouble(req.getParameter("amount"));

        HttpSession session = req.getSession(false);
        int tenantId = (Integer) session.getAttribute("tenant_id");

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            /* 1️⃣ INSERT PAYMENT / SETTLEMENT */
            String paySql =
                "INSERT INTO payments " +
                "(agreement_id, request_id, tenant_id, amount, payment_for, payment_status) " +
                "VALUES (?,?,?,?,?, 'PAID')";

            ps = con.prepareStatement(paySql);
            ps.setInt(1, agreementId);                    // ✅ REQUIRED
            ps.setInt(2, requestId);
            ps.setInt(3, tenantId);
            ps.setDouble(4, Math.abs(amount));
            ps.setString(5, amount > 0 ? "SETTLEMENT" : "REFUND");
            ps.executeUpdate();

            /* 2️⃣ UPDATE REQUEST STATUS */
            String updateSql =
                "UPDATE property_request " +
                "SET payment_status='PAID', status='SETTLEMENT_PAID' " +
                "WHERE request_id=?";

            ps = con.prepareStatement(updateSql);
            ps.setInt(1, requestId);
            ps.executeUpdate();

            con.commit();

            resp.sendRedirect("tenantDashboard.jsp");

        } catch (Exception e) {
            try {
                if (con != null) con.rollback(); // ✅ SAFETY
            } catch (Exception ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
        } finally {
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
    }
}
