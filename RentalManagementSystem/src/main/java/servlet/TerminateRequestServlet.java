package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import db.DBConnection;

@WebServlet("/terminateRequest")
public class TerminateRequestServlet extends HttpServlet {

protected void doPost(HttpServletRequest req, HttpServletResponse resp)
throws IOException {

int requestId = Integer.parseInt(req.getParameter("request_id"));

try(Connection con = DBConnection.getConnection()){

PreparedStatement ps = con.prepareStatement(
"SELECT * FROM property_request WHERE request_id=?");
ps.setInt(1,requestId);
ResultSet rs = ps.executeQuery();

if(rs.next()){
String type = rs.getString("agreement_type");
double refund=0;

if("RENT".equals(type)){
refund = rs.getDouble("deposit_amount") - rs.getDouble("rent_amount");
if(refund<0) refund=0;
}else{
LocalDate end = rs.getDate("renewed_until").toLocalDate();
long daysLeft = ChronoUnit.DAYS.between(LocalDate.now(), end);
refund = (rs.getDouble("rent_amount")/365)*daysLeft;
}

PreparedStatement upd = con.prepareStatement(
"UPDATE property_request SET terminated_at=NOW(), settlement_amount=? WHERE request_id=?");
upd.setDouble(1,refund);
upd.setInt(2,requestId);
upd.executeUpdate();
}

}catch(Exception e){e.printStackTrace();}

resp.sendRedirect("tenantDashboard.jsp");
}
}
