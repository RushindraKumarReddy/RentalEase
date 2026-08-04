package servlet;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

import db.DBConnection;

public class RentLeaseNotificationJob {

public static void run() throws Exception {

Connection con = DBConnection.getConnection();
LocalDate today = LocalDate.now();

PreparedStatement ps = con.prepareStatement(
"SELECT tenant_id,agreement_type,payment_status,renewed_until " +
"FROM property_request WHERE terminated_at IS NULL");
ResultSet rs = ps.executeQuery();

while(rs.next()){
int tenantId = rs.getInt("tenant_id");
String type = rs.getString("agreement_type");

if("RENT".equals(type) && !"PAID".equals(rs.getString("payment_status"))){
notify(con,tenantId,"Your rent payment is due.");
}

if("LEASE".equals(type) && rs.getDate("renewed_until")!=null){
long daysLeft = ChronoUnit.DAYS.between(
today, rs.getDate("renewed_until").toLocalDate());
if(daysLeft==30||daysLeft==7||daysLeft==0){
notify(con,tenantId,"Lease expires in "+daysLeft+" days");
}
}
}
}

static void notify(Connection con,int tenantId,String msg)throws Exception{
PreparedStatement ps = con.prepareStatement(
"INSERT INTO notification(tenant_id,message,notify_date) VALUES(?,?,CURDATE())");
ps.setInt(1,tenantId);
ps.setString(2,msg);
ps.executeUpdate();
}
}
