<h2>Agreement Received</h2>

<p>Please confirm the lease agreement.</p>

<form action="ConfirmAgreementServlet" method="post">
    <input type="hidden" name="request_id" value="<%=request.getParameter("rid")%>">
    <button type="submit">Confirm Agreement</button>
</form>
