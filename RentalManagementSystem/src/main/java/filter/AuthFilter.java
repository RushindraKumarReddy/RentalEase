package filter;

import java.io.IOException;
import javax.servlet.*;
import javax.servlet.http.*;

public  class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response,
                         FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;

        String uri = req.getRequestURI();
        String ctx = req.getContextPath();
        HttpSession session = req.getSession(false);

        /* ========== PUBLIC RESOURCES ========== */
        if (uri.equals(ctx + "/")
                || uri.endsWith("index.jsp")
                || uri.endsWith("tenantlogin.jsp")
                || uri.endsWith("ownerlogin.jsp")
                || uri.endsWith("adminlogin.jsp")
                || uri.endsWith("TenantLoginServlet")
                || uri.endsWith("OwnerLoginServlet")
                || uri.endsWith("AdminLoginServlet")
                || uri.endsWith("OwnerRegisterServlet")
                || uri.endsWith("TenantRegisterServlet")
                || uri.endsWith("tenantRegister.jsp")
                || uri.endsWith("ownerRegister.jsp")
                || uri.contains("/css/")
                || uri.contains("/images/")) {

            chain.doFilter(request, response);
            return;
        }

        /* ========== NO SESSION ========== */
        if (session == null || session.getAttribute("role") == null) {
            res.sendRedirect(ctx + "/index.jsp");
            return;
        }

        String role = session.getAttribute("role").toString();

        /* ========== ADMIN ========== */
        if (uri.startsWith(ctx + "/admin") && !"ADMIN".equals(role)) {
            res.sendRedirect(ctx + "/adminlogin.jsp");
            return;
        }

        /* ========== OWNER ========== */
        if (uri.startsWith(ctx + "/owner") && !"OWNER".equals(role)) {
            res.sendRedirect(ctx + "/ownerlogin.jsp");
            return;
        }

        /* ========== TENANT ========== */
        if (uri.startsWith(ctx + "/tenant") && !"TENANT".equals(role)) {
            res.sendRedirect(ctx + "/tenantlogin.jsp");
            return;
        }

        chain.doFilter(request, response);
    }

	@Override
	public void destroy() {
		// TODO Auto-generated method stub
		
	}

	@Override
	public void init(FilterConfig filterConfig) throws ServletException {
		// TODO Auto-generated method stub
		
	}
}
