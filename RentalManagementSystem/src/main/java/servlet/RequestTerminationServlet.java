package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import db.DBConnection;

@WebServlet("/RequestTerminationServlet")
public class RequestTerminationServlet extends HttpServlet {

protected void doPost(HttpServletRequest req, HttpServletResponse resp)
        throws IOException {

    int agreementId = Integer.parseInt(req.getParameter("agreement_id"));
    String reason = req.getParameter("reason");

    try (Connection con = DBConnection.getConnection()) {

        PreparedStatement ps = con.prepareStatement(
            "UPDATE agreement SET status='TERMINATED', " +
            "terminated_at=NOW(), termination_reason=? WHERE agreement_id=?"
        );
        ps.setString(1, reason);
        ps.setInt(2, agreementId);
        ps.executeUpdate();

        resp.sendRedirect("tenantDashboard.jsp?msg=termination_requested");

    } catch (Exception e) {
        e.printStackTrace();
    }
}
}
