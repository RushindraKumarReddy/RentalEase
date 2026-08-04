<%@ page import="java.sql.*" %>
<%@ page session="true" %>

<%
HttpSession s = request.getSession(false);
if (s == null || s.getAttribute("owner_id") == null) {
    response.sendRedirect("ownerlogin.jsp");
    return;
}

int ownerId = (Integer)s.getAttribute("owner_id");
int agreementId = Integer.parseInt(request.getParameter("agreement_id"));

Connection con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/rental_management","root","root");

/* CALCULATE REFUND */
PreparedStatement ps = con.prepareStatement(
    "SELECT a.advance_amount - IFNULL(SUM(p.amount),0) AS refund " +
    "FROM agreement a LEFT JOIN payments p " +
    "ON a.agreement_id=p.agreement_id AND p.payment_for='SETTLEMENT' " +
    "WHERE a.agreement_id=?"
);
ps.setInt(1, agreementId);
ResultSet rs = ps.executeQuery();
rs.next();

double refund = rs.getDouble("refund");
%>

<!DOCTYPE html>
<html>
<head>
<title>Settlement Approval</title>
<style>
body{font-family:Segoe UI;background:#eef2f7}
.card{width:450px;margin:60px auto;background:#fff;padding:25px;border-radius:15px}
input,button{width:100%;padding:12px;margin-top:10px}
button{background:#27ae60;color:#fff;border:none;border-radius:25px}
</style>
</head>

<body>
<div class="card">
<h3>Settlement Approval</h3>

<p>Refundable Advance: ₹<%=refund%></p>

<form action="OwnerSettlementServlet" method="post">
    <input type="hidden" name="agreement_id" value="<%=agreementId%>">
    <label>Final Amount</label>
    <input type="number" name="amount" value="<%=refund%>" required>
    <button>Approve & Pay</button>
</form>

</div>
</body>
</html>
