package servlet;


import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

import db.DBConnection;

@WebServlet("/OwnerFeedbackServlet")
public class OwnerFeedbackServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        try {
            String fromRole = req.getParameter("from_role");
            int fromId      = Integer.parseInt(req.getParameter("from_id"));
            String toRole   = req.getParameter("to_role");
            int toId        = Integer.parseInt(req.getParameter("to_id"));
            int agreementId = Integer.parseInt(req.getParameter("agreement_id"));
            int rating      = Integer.parseInt(req.getParameter("rating"));
            String comments = req.getParameter("comments");

            Connection con = DBConnection.getConnection();

            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO feedback " +
                "(from_role, from_id, to_role, to_id, agreement_id, rating, comments) " +
                "VALUES (?,?,?,?,?,?,?)"
            );

            ps.setString(1, fromRole);
            ps.setInt(2, fromId);
            ps.setString(3, toRole);
            ps.setInt(4, toId);
            ps.setInt(5, agreementId);
            ps.setInt(6, rating);
            ps.setString(7, comments);

            ps.executeUpdate();

            res.sendRedirect("ownerAgreementList.jsp?feedback=success");

        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}

