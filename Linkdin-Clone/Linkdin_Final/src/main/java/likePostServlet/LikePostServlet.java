package likePostServlet;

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
import java.sql.ResultSet;

@WebServlet("/LikePostServlet")
public class LikePostServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userEmail") == null) {
            response.sendRedirect("index.html");
            return;
        }

        String userEmail = (String) session.getAttribute("userEmail");
        String userName = (String) session.getAttribute("userName");
        int postId = Integer.parseInt(request.getParameter("postId"));

        String DB_URL = "jdbc:mysql://localhost:3336/linkedins";
        String DB_USERNAME = "root";
        String DB_PASSWORD = "Satej@123";

        try (Connection conn = DriverManager.getConnection(DB_URL, DB_USERNAME, DB_PASSWORD)) {
            // Check if the user already liked the post
            String checkQuery = "SELECT * FROM likes WHERE post_id = ? AND user_email = ?";
            try (PreparedStatement checkPst = conn.prepareStatement(checkQuery)) {
                checkPst.setInt(1, postId);
                checkPst.setString(2, userEmail);
                try (ResultSet rs = checkPst.executeQuery()) {
                    if (rs.next()) {
                        response.sendRedirect("Home.jsp"); // User already liked, so do nothing
                        return;
                    }
                }
            }

            // Insert new like
            String insertQuery = "INSERT INTO likes (post_id, user_email, user_name) VALUES (?, ?, ?)";
            try (PreparedStatement pst = conn.prepareStatement(insertQuery)) {
                pst.setInt(1, postId);
                pst.setString(2, userEmail);
                pst.setString(3, userName);
                pst.executeUpdate();
            }

            response.sendRedirect("Home.jsp"); // Refresh page to show updated like count
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("Error occurred: " + e.getMessage());
        }
    }
}
