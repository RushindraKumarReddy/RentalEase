package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import db.DBConnection;

@WebServlet("/AcceptRequestServlet")
public class AcceptRequestServlet extends HttpServlet {

protected void doPost(HttpServletRequest req, HttpServletResponse res)
throws IOException {

int requestId = Integer.parseInt(req.getParameter("request_id"));
String action = req.getParameter("action");

try {
Connection con = DBConnection.getConnection();
PreparedStatement ps = con.prepareStatement(
"UPDATE property_request SET status=? WHERE request_id=?");

ps.setString(1, action.equals("ACCEPT") ? "ACCEPTED" : "REJECTED");
ps.setInt(2, requestId);
ps.executeUpdate();

res.sendRedirect("ownerRequests.jsp");

} catch(Exception e){ e.printStackTrace(); }
}
}
