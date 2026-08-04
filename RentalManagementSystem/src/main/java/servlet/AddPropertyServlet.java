package servlet;

import java.io.File;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;

import db.DBConnection;

@WebServlet("/AddPropertyServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024, // 1MB
    maxFileSize = 1024 * 1024 * 5,    // 5MB
    maxRequestSize = 1024 * 1024 * 10 // 10MB
)
public class AddPropertyServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        try {
            HttpSession session = req.getSession(false);

            // 🔐 SESSION CHECK
            if (session == null || session.getAttribute("owner_id") == null) {
                res.sendRedirect("login.jsp");
                return;
            }

            int ownerId = (Integer) session.getAttribute("owner_id");

            String title = req.getParameter("title");
            String type = req.getParameter("type");
            double price = Double.parseDouble(req.getParameter("price"));
            int area= Integer.parseInt(req.getParameter("area"));
            String location=req.getParameter("location");
            System.out.print(location);

            // 📸 IMAGE PART
            Part imagePart = req.getPart("image");
            String originalFileName = imagePart.getSubmittedFileName();

            if (originalFileName == null || originalFileName.isEmpty()) {
                throw new RuntimeException("Image not selected");
            }

            // ✅ UNIQUE FILE NAME
            String fileName = System.currentTimeMillis() + "_" + originalFileName;

            // ✅ CORRECT IMAGE DIRECTORY
            String imageDir =
                getServletContext().getRealPath("") + File.separator + "property_images";

            File dir = new File(imageDir);
            if (!dir.exists()) {
                dir.mkdirs(); // create folder if missing
            }

            // ✅ FINAL FILE PATH
            String fullPath = imageDir + File.separator + fileName;
            imagePart.write(fullPath);

            // 🧾 SAVE TO DATABASE (ONLY FILE NAME)
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO properties(owner_id, title, type, price, image,area,location) VALUES (?, ?, ?, ?, ?, ?, ?)"
            );

            ps.setInt(1, ownerId);
            ps.setString(2, title);
            ps.setString(3, type);
            ps.setDouble(4, price);
            ps.setString(5, fileName);// ✅ ONLY filename
            ps.setInt(6, area);
            ps.setString(7, location);

            ps.executeUpdate();

            res.sendRedirect("ownerDashboard.jsp");

        } catch (Exception e) {
            e.printStackTrace();
            res.getWriter().println("Error uploading property");
        }
    }
}
