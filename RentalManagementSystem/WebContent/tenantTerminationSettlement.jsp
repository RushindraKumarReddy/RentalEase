<%@ page import="java.sql.*" %>
<%@ page import="db.DBConnection" %>
<%@ page session="true" %>

<%
/* 🔐 SESSION CHECK */
if (session == null || session.getAttribute("tenant_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

int tenantId = (Integer) session.getAttribute("tenant_id");

/* 🔍 REQUEST CHECK */
String reqParam = request.getParameter("request_id");
String agreementId = request.getParameter("agreement_id");
if (reqParam == null) {
    out.println("<h3>Invalid Request</h3>");
    return;
}
int requestId = Integer.parseInt(reqParam);
int agreeId=Integer.parseInt(agreementId);

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

/* VALUES */
double rentAmount = 0;
double depositAmount = 0;
double rentPaid = 0;
double settlement = 0;

try {
    con = DBConnection.getConnection();

    /* 1️⃣ FETCH RENT & DEPOSIT */
    String reqSql =
        "SELECT rent_amount, deposit_amount " +
        "FROM property_request " +
        "WHERE request_id=? AND tenant_id=? AND status='TERMINATED'";

    ps = con.prepareStatement(reqSql);
    ps.setInt(1, requestId);
    ps.setInt(2, tenantId);
    rs = ps.executeQuery();

    if (!rs.next()) {
        out.println("<h3>No terminated request found</h3>");
        return;
    }

    rentAmount = rs.getDouble("rent_amount");
    depositAmount = rs.getDouble("deposit_amount");

    rs.close();
    ps.close();

    /* 2️⃣ TOTAL RENT PAID */
    String paySql =
        "SELECT IFNULL(SUM(amount),0) AS rent_paid " +
        "FROM payments " +
        "WHERE request_id=? AND payment_for='RENT'";

    ps = con.prepareStatement(paySql);
    ps.setInt(1, requestId);
    rs = ps.executeQuery();

    if (rs.next()) {
        rentPaid = rs.getDouble("rent_paid");
    }

    /* 3️⃣ SETTLEMENT CALCULATION */
    double pendingRent = rentAmount - rentPaid;
    if (pendingRent < 0) pendingRent = 0;

    settlement = pendingRent - depositAmount;

%>

<!DOCTYPE html>
<html>
<head>
<title>Termination Settlement</title>

<style>
body {
    font-family: 'Segoe UI', sans-serif;
    background: #f4f6f9;
}
.card {
    max-width: 520px;
    margin: 50px auto;
    background: #fff;
    padding: 25px;
    border-radius: 12px;
    box-shadow: 0 10px 25px rgba(0,0,0,0.1);
}
.row {
    display: flex;
    justify-content: space-between;
    margin: 12px 0;
}
.total {
    font-size: 20px;
    font-weight: bold;
    color: #c0392b;
}
button {
    margin-top: 20px;
    width: 100%;
    padding: 14px;
    border: none;
    border-radius: 8px;
    background: #27ae60;
    color: #fff;
    font-size: 16px;
    cursor: pointer;
}
.refund {
    background: #2980b9;
}
</style>
</head>

<body>
<div class="card">
    <h2>Final Settlement</h2>

    <div class="row">
        <span>Total Rent</span>
        <span>₹ <%= rentAmount %></span>
    </div>

    <div class="row">
        <span>Rent Paid</span>
        <span>₹ <%= rentPaid %></span>
    </div>

    <div class="row">
        <span>Security Deposit</span>
        <span>- ₹ <%= depositAmount %></span>
    </div>

    <hr>

    <div class="row total">
        <span>Final Amount</span>
        <span>₹ <%= Math.abs(settlement) %></span>
    </div>

    <form action="TenantTerminationSettlementServlet" method="post">
        <input type="hidden" name="request_id" value="<%= requestId %>">
        <input type="hidden" name="agreement_id" value="<%= agreeId %>">
        
        <input type="hidden" name="amount" value="<%= settlement %>">

        <% if (settlement < 0) { %>
            <button class="refund">Claim Refund</button>
        <% } else { %>
            <button>Pay Owner</button>
        <% } %>
    </form>
</div>
</body>
</html>

<%
} catch (Exception e) {
    e.printStackTrace();
%>
    <h3 style="color:red;text-align:center;">Error loading settlement</h3>
<%
} finally {
    if (rs != null) rs.close();
    if (ps != null) ps.close();
    if (con != null) con.close();
}
%>
