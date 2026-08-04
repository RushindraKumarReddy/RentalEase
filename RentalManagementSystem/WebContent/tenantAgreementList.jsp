<%@ page import="java.sql.*" %>
<%
HttpSession s = request.getSession(false);
if (s == null || s.getAttribute("tenant_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}
int tenantId = (Integer) s.getAttribute("tenant_id");
%>

<html>
<head>
<title>My Agreements</title>
</head>

<body>
<h2>My Signed Agreements</h2>
<hr>

<table border="1" cellpadding="8">
<tr>
    <th>Property</th>
    <th>Owner</th>
    <th>Agreement Hash</th>
    <th>Blockchain TX</th>
    <th>Download</th>
</tr>

<%
Connection con = DriverManager.getConnection(
 "jdbc:mysql://localhost:3306/rental_management","root","root");

PreparedStatement ps = con.prepareStatement(
"SELECT a.*, o.name AS owner, p.title " +
"FROM agreement a " +
"JOIN property_request r ON a.request_id=r.request_id " +
"JOIN owner o ON r.owner_id=o.owner_id " +
"JOIN properties p ON r.property_id=p.property_id " +
"WHERE r.tenant_id=?");

ps.setInt(1, tenantId);
ResultSet rs = ps.executeQuery();

while(rs.next()){
%>

<tr>
<td><%=rs.getString("title")%></td>
<td><%=rs.getString("owner")%></td>
<td><%=rs.getString("agreement_hash")%></td>
<td><%=rs.getString("blockchain_tx")%></td>
<td>
    <a href="DownloadAgreementServlet?agreement_id=<%=rs.getInt("agreement_id")%>">
        Download PDF
    </a>
</td>
</tr>

<% } %>

</table>
</body>
</html>
