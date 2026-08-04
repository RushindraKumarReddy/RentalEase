<%@ page import="java.sql.*" %>
<%@ page import="db.DBConnection" %>

<%

if (session == null || session.getAttribute("tenant_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

int tenantId = (Integer) session.getAttribute("tenant_id");
int requestId = Integer.parseInt(request.getParameter("request_id"));

Connection con = DBConnection.getConnection();

PreparedStatement ps = con.prepareStatement(
    "SELECT s.amount, p.title " +
    "FROM settlements s " +
    "JOIN property_request pr ON s.request_id=pr.request_id " +
    "JOIN properties p ON pr.property_id=p.property_id " +
    "WHERE pr.request_id=? AND pr.tenant_id=? AND pr.status='SETTLEMENT_APPROVED'"
);

ps.setInt(1, requestId);
ps.setInt(2, tenantId);
ResultSet rs = ps.executeQuery();

if (!rs.next()) {
%>
    <p>No settlement pending.</p>
<%
    return;
}
%>

<h2>Settlement Payment</h2>

<p><b>Property:</b> <%= rs.getString("title") %></p>
<p><b>Amount to Pay:</b> ₹<%= rs.getInt("amount") %></p>

<form action="TenantSettlementPaymentServlet" method="post">
    <input type="hidden" name="request_id" value="<%= requestId %>">
    <button>Pay Settlement</button>
</form>
