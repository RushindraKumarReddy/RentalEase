<%@ page import="java.sql.*,java.time.*" %>
<%@ page session="true" %>

<%
HttpSession session1 = request.getSession(false);
if (session1 == null || session1.getAttribute("tenant_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

int tenantId = (Integer) session1.getAttribute("tenant_id");
int requestId = Integer.parseInt(request.getParameter("request_id"));

Connection con = DriverManager.getConnection(
    "jdbc:mysql://localhost:3306/rental_management", "root", "root");

/* 🔗 READ FROM AGREEMENT (NOT property_request) */
PreparedStatement ps = con.prepareStatement(
    "SELECT a.*, p.title " +
    "FROM agreement a " +
    "JOIN properties p ON a.property_id = p.property_id " +
    "WHERE a.request_id=? AND a.tenant_id=?"
);

ps.setInt(1, requestId);
ps.setInt(2, tenantId);

ResultSet rs = ps.executeQuery();
if (!rs.next()) {
    out.println("Invalid payment request");
    return;
}

/* ================= DATA ================= */
String agreementType = rs.getString("agreement_type"); // RENT / LEASE
String status = rs.getString("status");
int agreementId=rs.getInt("agreement_id");

double rent = rs.getDouble("rent_amount");
double lease = rs.getDouble("lease_amount");
double advance = rs.getDouble("advance_amount");

Date endDateSql = rs.getDate("end_date");
LocalDate endDate = endDateSql != null ? endDateSql.toLocalDate() : null;

String propertyTitle = rs.getString("title");

/* ================= PAYMENT LOGIC (FIXED) ================= */

double total = 0;
String paymentLabel = "";
String paymentFor = "";

LocalDate today = LocalDate.now();

/* 🔴 TERMINATED → REFUND (RENT ONLY) */
if ("TERMINATED".equals(status) 
        && "RENT".equalsIgnoreCase(agreementType)) {

    total = advance;
    paymentLabel = "Refund of Advance";
    paymentFor = "REFUND";

/* 🔵 LEASE → SINGLE PAYMENT */
} else if ("LEASE".equalsIgnoreCase(agreementType)
        && "PAYMENT_DUE".equals(status)) {

    total = lease;
    paymentLabel = "Lease Amount Payment";
    paymentFor = "LEASE";

/* 🟢 RENT → FIRST MONTH (Rent + Advance) */
} else if ("RENT".equalsIgnoreCase(agreementType)
        && "ADVANCE".equals(status)
       ) {

    total = rent + advance;
    paymentLabel = "First Month Rent + Advance";
    paymentFor = "ADVANCE";

/* 🟢 RENT → MONTHLY RENT */
} else if ("RENT".equalsIgnoreCase(agreementType)
        && "PAYMENT_DUE".equals(status)) {

    total = rent;
    paymentLabel = "Monthly Rent Payment";
    paymentFor = "RENT";

/* ❌ NO PAYMENT */
} else {
    out.println("No payment required at this time.");
    return;
}

%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Make Payment</title>

<link rel="stylesheet"
 href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

<style>
body {
    background: linear-gradient(135deg, #667eea, #764ba2);
    font-family: 'Segoe UI';
    min-height:100vh;
    display:flex;
    justify-content:center;
    align-items:center;
}
.payment-card {
    background:#fff;
    width:460px;
    border-radius:15px;
    padding:30px;
}
.amount-box {
    background:#f8f9fa;
    padding:20px;
    border-radius:10px;
    margin:20px 0;
}
.amount-row {
    display:flex;
    justify-content:space-between;
}
.total {
    font-size:22px;
    font-weight:bold;
    color:#27ae60;
}
.btn-pay {
    width:100%;
    padding:14px;
    border:none;
    border-radius:10px;
    background:#27ae60;
    color:#fff;
    font-weight:bold;
}
</style>
</head>

<body>

<div class="payment-card">

<h2 style="text-align:center">
<i class="fas fa-credit-card"></i> Payment Summary
</h2>

<p><b>Property:</b> <%= propertyTitle %></p>
<p><b>Agreement Type:</b> <%= agreementType %></p>
<p><b>Payment For:</b> <%= paymentLabel %></p>

<div class="amount-box">
    <div class="amount-row total">
        <span>Total Payable</span>
        <span>₹ <%= total %></span>
    </div>
</div>

<form action="PaymentServlet" method="post">
    <input type="hidden" name="request_id" value="<%= requestId %>">
    <input type="hidden" name="agreement_id" value="<%= agreementId %>">
    <input type="hidden" name="amount" value="<%= total %>">
   
    <input type="hidden" name="payment_for" value="<%= paymentFor %>">
    <button class="btn-pay">
        <i class="fas fa-lock"></i> Pay Securely
    </button>
</form>

</div>
</body>
</html>

<%
rs.close();
ps.close();
con.close();
%>
