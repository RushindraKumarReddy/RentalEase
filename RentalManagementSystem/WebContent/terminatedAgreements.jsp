<%@ page import="java.sql.*,db.DBConnection" %>
<%
if (session.getAttribute("owner_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}
int ownerId = (Integer) session.getAttribute("owner_id");
%>

<h2>Settlement</h2>

<table border="1" width="100%">
<tr>
    <th>Request</th>
    <th>Deposit</th>
    <th>Damages</th>
    <th>Finalize</th>
</tr>

<%
Connection con = DBConnection.getConnection();
PreparedStatement ps = con.prepareStatement(
    "SELECT request_id, deposit_amount FROM property_request " +
    "WHERE owner_id=? AND status='TERMINATED'"
);
ps.setInt(1, ownerId);
ResultSet rs = ps.executeQuery();

while (rs.next()) {
%>
<tr>
<form action="SettlementServlet" method="post">
    <td><%=rs.getInt("request_id")%></td>
    <td>₹ <%=rs.getDouble("deposit_amount")%></td>
    <td>
        <input type="number" name="damages" min="0" required>
        <input type="hidden" name="request_id" value="<%=rs.getInt("request_id")%>">
        <input type="hidden" name="deposit" value="<%=rs.getDouble("deposit_amount")%>">
    </td>
    <td><button>Finalize</button></td>
</form>
</tr>
<% } %>
</table>
