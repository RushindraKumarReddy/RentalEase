package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.SQLException;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import db.DBConnection;

@WebServlet("/SaveAgreementServlet")
public class SaveAgreementServlet extends HttpServlet {
	protected void doPost(HttpServletRequest req, HttpServletResponse res)
			throws IOException {

			int requestId = Integer.parseInt(req.getParameter("request_id"));
			String type = req.getParameter("agreement_type");

			Connection con = DBConnection.getConnection();
			PreparedStatement ps;
			try {
				ps = con.prepareStatement(
				 "INSERT INTO agreement(request_id,agreement_type,start_date,end_date,rent_amount,advance_amount,terms,status) " +
				 "VALUES(?,?,?,?,?,?,?, 'DRAFT')");
			

			ps.setInt(1, requestId);
			ps.setString(2, type);
			ps.setDate(3, Date.valueOf(req.getParameter("start_date")));
			ps.setDate(4, Date.valueOf(req.getParameter("end_date")));
			ps.setDouble(5, Double.parseDouble(req.getParameter("rent_amount")));
			ps.setDouble(6, Double.parseDouble(req.getParameter("advance_amount")));
			ps.setString(7, req.getParameter("terms"));

			ps.executeUpdate();
			res.sendRedirect("tenantDashboard.jsp");
			} catch (SQLException e) {
				// TODO Auto-generated catch block
				e.printStackTrace();
			}
			}


}
