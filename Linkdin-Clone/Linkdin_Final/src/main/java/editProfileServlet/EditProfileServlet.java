package editProfileServlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;

@WebServlet("/EditProfileServlet")
@MultipartConfig(fileSizeThreshold = 1024 * 1024 * 2, // 2MB
                 maxFileSize = 1024 * 1024 * 10, // 10MB
                 maxRequestSize = 1024 * 1024 * 50) // 50MB
public class EditProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String UPLOAD_DIR = "uploads";

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        String email = (String) session.getAttribute("userEmail");
        String name = request.getParameter("name");
        String bio = request.getParameter("bio");
        Part filePart = request.getPart("profilePicture");

        String fileName = email + ".jpg";
        String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIR;
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) uploadDir.mkdir();

        if (filePart != null && filePart.getSize() > 0) {
            filePart.write(uploadPath + File.separator + fileName);
        }

        String DB_URL = "jdbc:mysql://localhost:3336/linkedins";
        String DB_USERNAME = "root";
        String DB_PASSWORD = "Satej@123";

        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USERNAME, DB_PASSWORD)) {
            String query = "UPDATE users1 SET name = ?, bio = ?, profile_picture = ? WHERE email = ?";
            try (PreparedStatement pst = conn.prepareStatement(query)) {
                pst.setString(1, name);
                pst.setString(2, bio);
                pst.setString(3, fileName);
                pst.setString(4, email);
                pst.executeUpdate();
                
                session.setAttribute("userName", name);
                session.setAttribute("bio", bio);
                session.setAttribute("profilePicture", fileName);
                
                response.sendRedirect("Home.jsp");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("Error updating profile: " + e.getMessage());
        }
    }
}
