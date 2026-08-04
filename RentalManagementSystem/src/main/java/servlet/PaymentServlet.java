package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import db.DBConnection;

@WebServlet("/PaymentServlet")
public class PaymentServlet extends HttpServlet {

protected void doPost(HttpServletRequest req, HttpServletResponse resp)
        throws IOException {

    HttpSession s = req.getSession(false);
    if (s == null) {
        resp.sendRedirect("login.jsp");
        return;
    }

    int tenantId = (Integer) s.getAttribute("tenant_id");
    int agreementId = Integer.parseInt(req.getParameter("agreement_id"));
    String paymentFor = req.getParameter("payment_for");

    Connection con = null;

    try {
        con = DBConnection.getConnection();
        con.setAutoCommit(false);

        PreparedStatement ag = con.prepareStatement(
            "SELECT request_id, rent_amount, lease_amount, advance_amount  " +
            "FROM agreement WHERE agreement_id=?"
        );
        ag.setInt(1, agreementId);
        ResultSet a = ag.executeQuery();

        if (!a.next()) {
            throw new Exception("Agreement not found");
        }

        int requestId = a.getInt("request_id");

        if ("ADVANCE_RENT".equals(paymentFor)) {

            // 1️⃣ Advance
            insertPayment(con, agreementId, requestId, tenantId,
                    a.getDouble("advance_amount"), "ADVANCE");

            // 2️⃣ First Month Rent
            insertPayment(con, agreementId, requestId, tenantId,
                    a.getDouble("rent_amount"), "RENT");

            updateAgreement(con, agreementId, "ACTIVE",
                    LocalDate.now().plusMonths(1));

        } else if ("RENT".equals(paymentFor)) {

            insertPayment(con, agreementId, requestId, tenantId,
                    a.getDouble("rent_amount"), "RENT");

            updateAgreement(con, agreementId, "ACTIVE",
                    LocalDate.now().plusMonths(1));

        } else if ("LEASE".equals(paymentFor)) {

            insertPayment(con, agreementId, requestId, tenantId,
                    a.getDouble("lease_amount"), "LEASE");

            updateAgreement(con, agreementId, "ACTIVE", LocalDate.now().plusYears(1));
        }

        con.commit();
        resp.sendRedirect("tenantDashboard.jsp?msg=payment_success");

    } catch (Exception e) {
        e.printStackTrace();
        try { if (con != null) con.rollback(); } catch (Exception ex) {}
        resp.sendRedirect("error.jsp");
    }
}

private void insertPayment(Connection con, int agreementId, int requestId,
                           int tenantId, double amount, String type) throws Exception {

    PreparedStatement ps = con.prepareStatement(
        "INSERT INTO payments (agreement_id, request_id, tenant_id, amount, payment_for, payment_status) " +
        "VALUES (?, ?, ?, ?, ?,?)"
    );
    ps.setInt(1, agreementId);
    ps.setInt(2, requestId);
    ps.setInt(3, tenantId);
    ps.setDouble(4, amount);
    ps.setString(5, type);
    ps.setString(6, "PAID");
    ps.executeUpdate();
}

private void updateAgreement(Connection con, int agreementId,
                             String status, LocalDate nextDue) throws Exception {

    PreparedStatement ps = con.prepareStatement(
        "UPDATE agreement SET status=?, next_due_date=? WHERE agreement_id=?"
    );
    ps.setString(1, status);
    ps.setDate(2, nextDue == null ? null : Date.valueOf(nextDue));
    ps.setInt(3, agreementId);
    ps.executeUpdate();
}
}