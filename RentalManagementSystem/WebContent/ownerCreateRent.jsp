<%@ page import="java.sql.*" %>
<%@ page import="db.DBConnection" %>
<%@ page session="true" %>

<%
if (session == null || session.getAttribute("owner_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

int ownerId = (Integer) session.getAttribute("owner_id");

Connection con = DBConnection.getConnection();

/* 🔎 Fetch only RENTED tenants */
PreparedStatement ps = con.prepareStatement(
    "SELECT a.agreement_id, t.tenant_id, t.name, t.phone, " +
    "p.title, a.rent_amount ,pr.request_id " +
    "FROM agreement a " +
    "JOIN property_request pr ON a.request_id = pr.request_id " +
    "JOIN tenant t ON pr.tenant_id = t.tenant_id " +
    "JOIN properties p ON pr.property_id = p.property_id " +
    "WHERE pr.owner_id = ? " +
    "AND a.status = 'ACTIVE' " +
    "AND a.agreement_type = 'RENT'"
);
ps.setInt(1, ownerId);
ResultSet rs = ps.executeQuery();
%>

<!DOCTYPE html>
<html>
<head>
<title>Generate Monthly Rent</title>

<style>
body { font-family: Segoe UI; background:#f4f6fb; padding:30px; }
h2 { text-align:center; margin-bottom:30px; }

table {
    width:95%;
    margin:auto;
    border-collapse:collapse;
    background:#fff;
    box-shadow:0 8px 20px rgba(0,0,0,0.08);
}

th, td {
    padding:12px;
    border-bottom:1px solid #ddd;
    text-align:center;
}

th { background:#2c3e50; color:white; }

.btn {
    padding:8px 18px;
    border:none;
    border-radius:20px;
    background:#27ae60;
    color:white;
    cursor:pointer;
}

.badge {
    padding:6px 12px;
    border-radius:14px;
    background:#d4edda;
    color:#155724;
    font-weight:bold;
}
</style>
</head>

<body>

<h2>Generate Monthly Rent</h2>

<table>
<tr>
    <th>Tenant</th>
    <th>Phone</th>
    <th>Property</th>
    <th>Monthly Rent</th>
    <th>Status</th>
    <th>Action</th>
</tr>

<%
boolean hasData = false;
while (rs.next()) {
    hasData = true;
%>

<tr>
    <td><%= rs.getString("name") %></td>
    <td><%= rs.getString("phone") %></td>
    <td><%= rs.getString("title") %></td>
    <td>₹ <%= rs.getDouble("rent_amount") %></td>
    <td><span class="badge">RENTED</span></td>
    <td>
        <form action="GenerateRentServlet" method="post">
            <input type="hidden" name="agreement_id"
                   value="<%= rs.getInt("agreement_id") %>">
            <input type="hidden" name="request_id"
                   value="<%= rs.getInt("request_id") %>">
            <button class="btn">Generate Rent</button>
        </form>
    </td>
</tr>

<% } %>

</table>

<% if (!hasData) { %>
    <p style="text-align:center;color:#777;margin-top:20px;">
        No active rented tenants available.
    </p>
<% } %>

</body>
</html>

<%
rs.close();
ps.close();
con.close();
%>
