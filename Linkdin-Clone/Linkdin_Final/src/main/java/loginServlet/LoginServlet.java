package loginServlet;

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

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public LoginServlet() {
        super();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        // Database credentials
        String DB_URL = "jdbc:mysql://localhost:3336/linkedins"; 
        String DB_USERNAME = "root"; 
        String DB_PASSWORD = "Satej@123"; 

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            try (Connection conn = DriverManager.getConnection(DB_URL, DB_USERNAME, DB_PASSWORD)) {
                String query = "SELECT * FROM users1 WHERE email = ? AND password = ?";
                try (PreparedStatement pst = conn.prepareStatement(query)) {
                    pst.setString(1, email);
                    pst.setString(2, password);

                    try (ResultSet rs = pst.executeQuery()) {
                        if (rs.next()) {
                            // Get user details
                            String name = rs.getString("name");
                            String profilePicture = rs.getString("profile_picture"); // Fetch profile picture
                            String bio = rs.getString("bio"); // Fetch bio

                            // Store user details in session
                            HttpSession session = request.getSession();
                            session.setAttribute("userName", name);
                            session.setAttribute("userEmail", email);
                            session.setAttribute("profilePicture", profilePicture);
                            session.setAttribute("bio", bio);

                            // Redirect to HomeServlet
                            response.sendRedirect("HomeServlet");
                        } else {
                            response.getWriter().write(
                                "<h3 style='color:red;'>Invalid email or password! Please try again.</h3>"
                            );
                        }
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("Error occurred: " + e.getMessage());
        }
    }
}
