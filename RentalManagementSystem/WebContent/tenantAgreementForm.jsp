<%@ page import="java.sql.*" %>
<%
HttpSession s = request.getSession(false);
if (s == null || s.getAttribute("tenant_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

int tenantId = (Integer) s.getAttribute("tenant_id");
int requestId = Integer.parseInt(request.getParameter("request_id"));
%>

<!DOCTYPE html>
<html>
<head>
<title>Fill Agreement</title>
<style>
body { background:#f4f6f9; font-family:Segoe UI; }
.card {
    max-width:500px; margin:40px auto; background:#fff;
    padding:30px; border-radius:10px;
}
input, select, textarea {
    width:100%; padding:10px; margin:8px 0;
}
button {
    width:100%; padding:12px;
    background:#3498db; color:#fff;
    border:none; border-radius:8px;
}
</style>
</head>

<body>
<div class="card">
<h2>Agreement Details</h2>

<form action="SaveAgreementServlet" method="post">
<input type="hidden" name="request_id" value="<%=requestId%>">

<label>Agreement Type</label>
<select name="agreement_type" required>
    <option value="RENT">Rent</option>
    <option value="LEASE">Lease</option>
</select>

<label>Start Date</label>
<input type="date" name="start_date" required>

<label>End Date</label>
<input type="date" name="end_date" required>

<label>Monthly Rent</label>
<input type="number" name="rent_amount" required>

<label>Advance Amount</label>
<input type="number" name="advance_amount" required>

<label>Terms & Conditions</label>
<textarea name="terms" required></textarea>

<button type="submit">Submit Agreement</button>
</form>
</div>
</body>
</html>
