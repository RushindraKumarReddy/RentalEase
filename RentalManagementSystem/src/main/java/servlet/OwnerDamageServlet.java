package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import db.DBConnection;

@WebServlet("/OwnerDamageServlet")
public class OwnerDamageServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws IOException {

        int requestId = Integer.parseInt(req.getParameter("request_id"));
        double damage = Double.parseDouble(req.getParameter("damage"));

        try (Connection con = DBConnection.getConnection()) {

            String sql =
                "UPDATE property_request " +
                "SET settlement_amount = ? " +
                "WHERE request_id=?";

            PreparedStatement ps = con.prepareStatement(sql);
            ps.setDouble(1, damage);
            ps.setInt(2, requestId);
            ps.executeUpdate();

            resp.sendRedirect("ownerDashboard.jsp");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
