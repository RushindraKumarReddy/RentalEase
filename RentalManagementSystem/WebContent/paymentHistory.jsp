<%@ page import="java.sql.*" %>
<%@ page session="true" %>

<%
int agreementId = Integer.parseInt(request.getParameter("agreement_id"));

Connection con = DriverManager.getConnection(
    "jdbc:mysql://localhost:3306/rental_management","root","root");

PreparedStatement ps = con.prepareStatement(
    "SELECT payment_for, amount, payment_status, paid_at " +
    "FROM payments WHERE agreement_id=? ORDER BY paid_at DESC"
);
ps.setInt(1, agreementId);
ResultSet rs = ps.executeQuery();
%>

<!DOCTYPE html>
<html>
<head>
<title>Payment History</title>
<style>
table {
    width:80%;
    margin:auto;
    border-collapse:collapse;
}
th, td {
    padding:12px;
    border-bottom:1px solid #ddd;
}
th { background:#f4f4f4; }
.paid { color:green; font-weight:bold; }
</style>
</head>

<body>
<h2 style="text-align:center">Payment History</h2>

<table>
<tr>
    <th>Type</th>
    <th>Amount</th>
    <th>Status</th>
    <th>Date</th>
</tr>

<% while(rs.next()) { %>
<tr>
    <td><%= rs.getString("payment_for") %></td>
    <td>₹<%= rs.getDouble("amount") %></td>
    <td class="paid"><%= rs.getString("payment_status") %></td>
    <td><%= rs.getTimestamp("paid_at") %></td>
</tr>
<% } %>

</table>
</body>
</html>

<%
rs.close(); ps.close(); con.close();
%>
