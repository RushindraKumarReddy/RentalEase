<%@ page import="java.sql.*" %>
<%@ page import="db.DBConnection" %>
<%@ page session="true" %>

<%
if (session == null || session.getAttribute("owner_id") == null) {
    response.sendRedirect("login.jsp");
    return;
}

int requestId = Integer.parseInt(request.getParameter("request_id"));
%>

<!DOCTYPE html>
<html>
<head>
<title>Add Damage Amount</title>
<style>
body{font-family:Segoe UI;background:#f4f6f9}
.card{max-width:400px;margin:50px auto;background:#fff;padding:25px;border-radius:10px}
input,button{width:100%;padding:12px;margin-top:10px}
button{background:#c0392b;color:#fff;border:none}
</style>
</head>
<body>

<div class="card">
<h2>Add Damage Charges</h2>

<form action="OwnerDamageServlet" method="post">
    <input type="hidden" name="request_id" value="<%=requestId%>">

    <label>Damage Amount</label>
    <input type="number" step="0.01" name="damage" required>

    <button>Submit</button>
</form>
</div>

</body>
</html>
