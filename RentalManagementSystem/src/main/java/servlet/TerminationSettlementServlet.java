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

@WebServlet("/TerminationSettlementServlet")
public class TerminationSettlementServlet extends HttpServlet {

protected void doPost(HttpServletRequest req, HttpServletResponse res)
throws IOException {

int requestId = Integer.parseInt(req.getParameter("request_id"));
double amount = Double.parseDouble(req.getParameter("amount"));

HttpSession session = req.getSession();
int tenantId = (Integer) session.getAttribute("tenant_id");

try {
Connection con = DBConnection.getConnection();

// 🔹 GET AGREEMENT ID
PreparedStatement ps0 = con.prepareStatement(
"SELECT agreement_id FROM agreement WHERE request_id=?"
);
ps0.setInt(1, requestId);
ResultSet rs0 = ps0.executeQuery();
rs0.next();
int agreementId = rs0.getInt("agreement_id");

// 🔹 INSERT PAYMENT (SETTLEMENT)
PreparedStatement ps1 = con.prepareStatement(
"INSERT INTO payments " +
"(agreement_id, request_id, tenant_id, amount, payment_for, payment_status) " +
"VALUES (?, ?, ?, ?, 'SETTLEMENT', 'PAID')"
);
ps1.setInt(1, agreementId);
ps1.setInt(2, requestId);
ps1.setInt(3, tenantId);
ps1.setDouble(4, amount);
ps1.executeUpdate();

// 🔹 CLOSE AGREEMENT
PreparedStatement ps2 = con.prepareStatement(
"UPDATE agreement SET status='CLOSED' WHERE agreement_id=?"
);
ps2.setInt(1, agreementId);
ps2.executeUpdate();

// 🔹 UPDATE REQUEST
PreparedStatement ps3 = con.prepareStatement(
"UPDATE property_request SET settlement_status='PAID' WHERE request_id=?"
);
ps3.setInt(1, requestId);
ps3.executeUpdate();

res.sendRedirect("tenantDashboard.jsp");

} catch (Exception e) {
e.printStackTrace();
}
}
}

