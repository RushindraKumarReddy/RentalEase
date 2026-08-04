<%@ page import="java.sql.*" %>
<%@ page session="true" %>

<%
HttpSession s = request.getSession(false);
int tenantId = (Integer) s.getAttribute("tenant_id");
int agreementId = Integer.parseInt(request.getParameter("agreement_id"));

Connection con = DriverManager.getConnection(
    "jdbc:mysql://localhost:3306/rental_management","root","root");

/* Agreement info */
PreparedStatement ps = con.prepareStatement(
    "SELECT agreement_type, status FROM agreement WHERE agreement_id=?"
);
ps.setInt(1, agreementId);
ResultSet a = ps.executeQuery();
a.next();

String type = a.getString("agreement_type");
String status = a.getString("status");

boolean eligible = true;
String reason = "";

/* RENT → check current month rent */
if ("RENT".equals(type)) {

    PreparedStatement ps2 = con.prepareStatement(
        "SELECT COUNT(*) FROM payments " +
        "WHERE agreement_id=? AND payment_for='RENT' " +
        "AND MONTH(paid_at)=MONTH(CURDATE()) " +
        "AND YEAR(paid_at)=YEAR(CURDATE())"
    );
    ps2.setInt(1, agreementId);
    ResultSet rs2 = ps2.executeQuery();
    rs2.next();

    if (rs2.getInt(1) == 0) {
        eligible = false;
        reason = "Please pay current month rent before termination.";
    }
}
%>

<!DOCTYPE html>
<html>
<head>
<title>Termination Eligibility</title>
</head>

<body>
<h2>Termination Check</h2>

<% if (eligible) { %>
    <p style="color:green;">✅ You are eligible to terminate the agreement</p>

    <form action="RequestTerminationServlet" method="post">
        <input type="hidden" name="agreement_id" value="<%=agreementId%>">
        <textarea name="reason" placeholder="Reason for termination" required></textarea><br><br>
        <button type="submit">Request Termination</button>
    </form>

<% } else { %>
    <p style="color:red;">❌ <%= reason %></p>
<% } %>

</body>
</html>

<%
con.close();
%>
