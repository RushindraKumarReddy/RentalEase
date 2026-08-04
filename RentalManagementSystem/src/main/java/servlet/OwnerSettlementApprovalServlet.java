package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import db.DBConnection;

@WebServlet("/OwnerSettlementApprovalServlet")
public class OwnerSettlementApprovalServlet extends HttpServlet {

protected void doPost(HttpServletRequest req, HttpServletResponse resp)
        throws IOException {
    String request_Id=req.getParameter("request_id");
    String agreementIdStr = req.getParameter("agreement_id");
    String refundStr = req.getParameter("refund_amount");
    String tenant_id=req.getParameter("tenant_id");

    // 🔍 DEBUG (TEMPORARY)
    System.out.println("agreement_id = " + agreementIdStr);
    System.out.println("refund_amount = " + refundStr);
    System.out.println("agreement_id = " + request_Id);
    System.out.println("refund_amount = " + tenant_id);

    

    if (agreementIdStr == null || refundStr == null) {
        resp.sendRedirect("error.jsp?msg=missing_parameters");
        return;
    }

    int agreementId = Integer.parseInt(agreementIdStr);
    double refundAmount = Double.parseDouble(refundStr);
    int requestId=Integer.parseInt(request_Id);
    int tenantId=Integer.parseInt(tenant_id);

    try {
        Connection con = DBConnection.getConnection();

        PreparedStatement ps = con.prepareStatement(
            "INSERT INTO payments (agreement_id, amount, payment_for, request_id ,tenant_id) " +
            "VALUES (?, ?, 'REFUND',? ,?)"
        );
        ps.setInt(1, agreementId);
        ps.setDouble(2, refundAmount);
        ps.setInt(3, requestId);
        ps.setInt(4, tenantId);
        ps.executeUpdate();

        con.prepareStatement(
            "UPDATE agreement SET status='TERMINATED' WHERE agreement_id="+agreementId
        ).executeUpdate();

        con.prepareStatement(
        		"UPDATE property_request SET settlement_amount=" + refundAmount +
        		", payment_status='NOT PAID' WHERE request_id=" + requestId
            ).executeUpdate();
        System.out.print("done");
       resp.sendRedirect("ownerAgreementList.jsp?msg=settlement_done");

    } catch (Exception e) {
        e.printStackTrace();
        resp.sendRedirect("error.jsp");
    }
}
}
