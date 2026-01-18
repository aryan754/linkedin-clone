package deletePostServlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;

@WebServlet("/DeletePostServlett")
public class DeletePostServlett extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userEmail") == null) {
            response.sendRedirect("index.html");
            return;
        }

        String loggedInUser = (String) session.getAttribute("userEmail");
        int postId = Integer.parseInt(request.getParameter("postId"));

        String DB_URL = "jdbc:mysql://localhost:3336/linkedins"; 
        String DB_USERNAME = "root"; 
        String DB_PASSWORD = "Satej@123"; 

        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USERNAME, DB_PASSWORD)) {
            String query = "DELETE FROM posts WHERE id = ? AND user_email = ?";
            try (PreparedStatement pst = conn.prepareStatement(query)) {
                pst.setInt(1, postId);
                pst.setString(2, loggedInUser);

                int rowsAffected = pst.executeUpdate();
                if (rowsAffected > 0) {
                    response.sendRedirect("displayPosts.jsp");
                } else {
                    response.getWriter().write("Error: You can only delete your own posts.");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("Error occurred: " + e.getMessage());
        }
    }
}