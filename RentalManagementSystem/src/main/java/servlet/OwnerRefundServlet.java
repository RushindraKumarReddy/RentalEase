package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import db.DBConnection;

@WebServlet("/OwnerRefundServlet")
public class OwnerRefundServlet extends HttpServlet {

protected void doPost(HttpServletRequest req, HttpServletResponse res)
        throws IOException {

    int agreementId = Integer.parseInt(req.getParameter("agreement_id"));
    int requestId = Integer.parseInt(req.getParameter("request_id"));
    int tenantId = Integer.parseInt(req.getParameter("tenant_id"));
    double amount = Double.parseDouble(req.getParameter("amount"));

    try (Connection con = DBConnection.getConnection()) {

        // 🔹 INSERT REFUND PAYMENT
        PreparedStatement ps = con.prepareStatement(
        		"UPDATE payments SET payment_status='PAID' WHERE request_id=? AND agreement_id=? AND tenant_id=?  AND payment_status='NOT PAID' "
      
        );
        ps.setInt(1,  requestId );
        ps.setInt(2, agreementId);
        ps.setInt(3, tenantId);
       
        ps.executeUpdate();

        // 🔹 MARK REQUEST AS SETTLED
        PreparedStatement upd = con.prepareStatement(
            "UPDATE property_request SET status='SETTLEMENT_PAID' ,payment_status='PAID' WHERE request_id=?"
        );
        upd.setInt(1, requestId);
        upd.executeUpdate();

        res.sendRedirect("ownerDashboard.jsp?refund=success");

    } catch (Exception e) {
        e.printStackTrace();
        res.sendRedirect("ownerDashboard.jsp?refund=error");
    }
}
}
