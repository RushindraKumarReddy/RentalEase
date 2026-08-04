<%@ page import="java.sql.*,java.time.*" %>
<%@ page session="true" %>

<%
HttpSession session1 = request.getSession(false);
if (session1 == null || session1.getAttribute("tenant_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

int tenantId = (Integer) session1.getAttribute("tenant_id");

Connection con = DriverManager.getConnection(
    "jdbc:mysql://localhost:3306/rental_management", "root", "root");

PreparedStatement ps = con.prepareStatement(
    "SELECT pr.*, p.title, p.location " +
    "FROM property_request pr " +
    "JOIN properties p ON pr.property_id = p.property_id " +
    "WHERE pr.tenant_id=? AND pr.owner_signed_at IS NOT NULL AND pr.terminated_at IS NULL"
);
ps.setInt(1, tenantId);
ResultSet rs = ps.executeQuery();

LocalDate today = LocalDate.now();
%>

<!DOCTYPE html>
<html>
<head>
<title>Confirmed Requests</title>
<style>
body { background:#f4f6f8;font-family:Segoe UI;padding:30px;}
.card {background:#fff;padding:20px;border-radius:10px;margin-bottom:20px;
box-shadow:0 4px 15px rgba(0,0,0,.1);}
.btn {padding:10px 20px;border:none;border-radius:20px;
background:#27ae60;color:#fff;font-weight:bold;cursor:pointer;}
.muted {color:#7f8c8d;font-weight:600;}
</style>
</head>
<body>

<h2>Confirmed Agreements</h2>

<%
boolean found=false;
while(rs.next()){
found=true;

String type = rs.getString("agreement_type");
String paymentStatus = rs.getString("payment_status");
boolean allowPayment=false;
String msg="";

if("RENT".equalsIgnoreCase(type)){
    if(!"PAID".equals(paymentStatus)){
        allowPayment=true;
    }else{
        msg="Next rent will be available next month";
    }
}

if("LEASE".equalsIgnoreCase(type)){
    Date renewUntil = rs.getDate("renewed_until");
    if(renewUntil!=null){
        LocalDate expiry = renewUntil.toLocalDate();
        if(!today.isBefore(expiry)){
            allowPayment=true;
            msg="Lease expired. Renewal required.";
        }else{
            msg="Lease active until " + expiry;
        }
    }
}
%>

<div class="card">
    <h3><%= rs.getString("title") %></h3>
    <p><%= rs.getString("location") %></p>
    <p>Type: <b><%= type %></b></p>
    <p>Rent: ₹<%= rs.getDouble("rent_amount") %></p>

    <% if(allowPayment){ %>
    <form action="tenantPayment.jsp" method="get">
        <input type="hidden" name="request_id" value="<%= rs.getInt("request_id") %>">
        <button class="btn">
            <%= "LEASE".equals(type) ? "Renew Lease" : "Pay Rent" %>
        </button>
    </form>
    <% } else { %>
        <p class="muted"><%= msg %></p>
    <% } %>

    <form action="terminateRequest" method="post">
        <input type="hidden" name="request_id" value="<%= rs.getInt("request_id") %>">
        <button class="btn" style="background:#e74c3c">Terminate</button>
    </form>
</div>

<% } if(!found){ %>
<p>No active agreements</p>
<% } %>

</body>
</html>

<%
rs.close(); ps.close(); con.close();
%>
