package servlet;

import java.io.IOException;
import java.sql.*;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import db.DBConnection;

@WebServlet("/SettlementServlet")
public class SettlementServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        int requestId = Integer.parseInt(req.getParameter("request_id"));
        double deposit = Double.parseDouble(req.getParameter("deposit"));
        double damages = Double.parseDouble(req.getParameter("damages"));



        double settlement = deposit - damages;
        if (settlement < 0) settlement = 0;

        try (Connection con = DBConnection.getConnection()) {

            PreparedStatement ps = con.prepareStatement(
                "UPDATE property_request " +
                "SET settlement_amount=?, status='COMPLETED' " +
                "WHERE request_id=?"
            );
            ps.setDouble(1, settlement);
            ps.setInt(2, requestId);
            ps.executeUpdate();

            resp.sendRedirect("ownerDashboard.jsp");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
