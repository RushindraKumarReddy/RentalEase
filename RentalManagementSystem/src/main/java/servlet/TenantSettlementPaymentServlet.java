package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import db.DBConnection;

@WebServlet("/TenantSettlementPaymentServlet")
public class TenantSettlementPaymentServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws IOException {

        try {
            int requestId = Integer.parseInt(req.getParameter("request_id"));

            Connection con = DBConnection.getConnection();

            PreparedStatement ps = con.prepareStatement(
                "UPDATE property_request SET status='SETTLEMENT_PAID' WHERE request_id=?"
            );
            ps.setInt(1, requestId);
            ps.executeUpdate();

            res.sendRedirect("tenantAgreements.jsp");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
