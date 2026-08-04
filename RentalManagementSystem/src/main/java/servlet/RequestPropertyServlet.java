package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import db.DBConnection;

@WebServlet("/RequestPropertyServlet")
public class RequestPropertyServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
      
        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("tenant_id") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        int tenantId = (Integer) session.getAttribute("tenant_id");
        int propertyId = Integer.parseInt(request.getParameter("property_id"));

        try {
            Connection con = DBConnection.getConnection();

            // 🔹 Get owner_id from property
            PreparedStatement ps1 = con.prepareStatement(
                "SELECT owner_id ,price ,type FROM properties WHERE property_id=?");
            ps1.setInt(1, propertyId);

            ResultSet rs = ps1.executeQuery();
            rs.next();
            int ownerId = rs.getInt("owner_id");
            int rent= (int)rs.getDouble("price");
            String type= rs.getString("type");

            // 🔹 Insert request
            if("RENT".equalsIgnoreCase(type)) {
            PreparedStatement ps2 = con.prepareStatement(
                "INSERT INTO property_request (tenant_id, property_id, owner_id, rent_amount) VALUES (?, ?, ?,?)");

            ps2.setInt(1, tenantId);
            ps2.setInt(2, propertyId);
            ps2.setInt(3, ownerId);
            ps2.setInt(4, rent);
            ps2.executeUpdate();
            }
            else {
            	PreparedStatement ps2 = con.prepareStatement(
                        "INSERT INTO property_request (tenant_id, property_id, owner_id, deposit_amount) VALUES (?, ?, ?,?)");

                    ps2.setInt(1, tenantId);
                    ps2.setInt(2, propertyId);
                    ps2.setInt(3, ownerId);
                    ps2.setInt(4, rent);
                    ps2.executeUpdate();
            }
             

            response.sendRedirect("tenantDashboard.jsp?msg=requested");
            return;

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
