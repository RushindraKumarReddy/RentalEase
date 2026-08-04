package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import db.DBConnection;

@WebServlet("/terminateAgreement")
public class TerminateAgreementServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int agreementId = Integer.parseInt(request.getParameter("agreement_id"));
        LocalDate terminationDate = LocalDate.now();

        Connection con = DBConnection.getConnection();

        PreparedStatement ps;
		try {
			ps = con.prepareStatement(
			    "SELECT * FROM agreement WHERE agreement_id=?"
			);
		
        ps.setInt(1, agreementId);
        ResultSet rs = ps.executeQuery();

        if (rs.next()) {

            String type = rs.getString("agreement_type");
            double refund = 0;

            if ("RENT".equals(type)) {
                double advance = rs.getDouble("advance_amount");
                double pendingRent = getPendingRent(agreementId, con);
                refund = calculateRentRefund(advance, pendingRent);

            } else {
                refund = calculateLeaseRefund(
                    rs.getDouble("lease_amount"),
                    rs.getDate("start_date").toLocalDate(),
                    rs.getDate("end_date").toLocalDate(),
                    terminationDate
                );
            }

            PreparedStatement insert = con.prepareStatement(
                "INSERT INTO termination (agreement_id, termination_date, refund_amount) VALUES (?, ?, ?)"
            );
            insert.setInt(1, agreementId);
            insert.setDate(2, Date.valueOf(terminationDate));
            insert.setDouble(3, refund);
            insert.executeUpdate();

            PreparedStatement update = con.prepareStatement(
                "UPDATE agreement SET status='TERMINATED' WHERE agreement_id=?"
            );
            update.setInt(1, agreementId);
            update.executeUpdate();
        }

        response.sendRedirect("tenantDashboard.jsp");
		} catch (SQLException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
    }

    private double getPendingRent(int agreementId, Connection con) {
		// TODO Auto-generated method stub
		return 0;
	}

	public double calculateLeaseRefund(
            double leaseAmount,
            LocalDate startDate,
            LocalDate endDate,
            LocalDate terminationDate) {

        long totalDays = ChronoUnit.DAYS.between(startDate, endDate);
        long usedDays  = ChronoUnit.DAYS.between(startDate, terminationDate);
        long remainingDays = totalDays - usedDays;

        double perDay = leaseAmount / totalDays;
        return perDay * remainingDays;
    }


    public double calculateRentRefund(double advance, double pendingRent) {
        double refund = advance - pendingRent;
        return refund > 0 ? refund : 0;
    }



	public boolean isRentPaymentAllowed(LocalDate today, int dueDay) {
	    return today.getDayOfMonth() >= dueDay;
	}

}
