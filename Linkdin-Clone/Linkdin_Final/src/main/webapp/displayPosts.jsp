<%@ page import="java.sql.*" %>
<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<html>
<head>
    <title>All Posts</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <script src="https://kit.fontawesome.com/a076d05399.js" crossorigin="anonymous"></script>

    <style>
        /* General Styling */
        body {
            background: #f8f9fa; /* Light Background */
            font-family: 'Arial', sans-serif;
        }

        .container {
            max-width: 750px;
            margin: 30px auto;
        }

        /* Header */
        .header {
            background: #007bff; /* Blue Header */
            color: white;
            padding: 15px;
            text-align: center;
            border-radius: 8px;
            font-size: 22px;
            font-weight: bold;
        }

        /* Post Card */
        .post-card {
            background: white;
            border-radius: 10px;
            padding: 20px;
            margin-bottom: 20px;
            border: 1px solid #d1e4ff;
            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.1);
            transition: transform 0.3s ease-in-out;
        }

        .post-card:hover {
            transform: scale(1.02);
            box-shadow: 0 6px 15px rgba(0, 0, 0, 0.15);
        }

        /* Profile Avatar */
        .profile-icon {
            width: 50px;
            height: 50px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: bold;
            font-size: 18px;
            text-transform: uppercase;
        }

        /* Dynamic Avatar Colors (Shades of Blue) */
        .profile-1 { background: #3498db; }
        .profile-2 { background: #2980b9; }
        .profile-3 { background: #1e88e5; }
        .profile-4 { background: #1565c0; }
        .profile-5 { background: #0d47a1; }

        /* Post Content */
        .post-content {
            font-size: 16px;
            color: #333;
        }

        /* Buttons */
        .btn-like, .btn-delete {
            border: none;
            font-size: 14px;
            padding: 8px 15px;
            border-radius: 8px;
            transition: 0.3s;
        }

        .btn-like {
            background: #007bff;
            color: white;
        }

        .btn-like:hover {
            background: #0056b3;
        }

        .btn-delete {
            background: #ff4d4d;
            color: white;
        }

        .btn-delete:hover {
            background: #cc0000;
        }

        /* Time Formatting */
        .post-time {
            font-size: 12px;
            color: #777;
        }
    </style>
</head>
<body>

    <div class="container">
        <div class="header">📢 All Posts</div>

        <%
            HttpSession sessionUser = request.getSession(false);
            String loggedInUser = (sessionUser != null) ? (String) sessionUser.getAttribute("userEmail") : null;

            String DB_URL = "jdbc:mysql://localhost:3336/linkedins"; 
            String DB_USERNAME = "root"; 
            String DB_PASSWORD = "Satej@123"; 

            try (Connection conn = DriverManager.getConnection(DB_URL, DB_USERNAME, DB_PASSWORD)) {
                String query = "SELECT * FROM posts ORDER BY created_at DESC";
                try (PreparedStatement pst = conn.prepareStatement(query)) {
                    try (ResultSet rs = pst.executeQuery()) {
                        int profileColorIndex = 1; // Used for rotating avatar colors
                        while (rs.next()) {
                            int postId = rs.getInt("id");
                            String userName = rs.getString("user_name");
                            String userEmail = rs.getString("user_email");
                            String content = rs.getString("content");
                            Timestamp createdAt = rs.getTimestamp("created_at");

                            // Assigning a different profile color
                            String profileColorClass = "profile-" + ((profileColorIndex % 5) + 1);
                            profileColorIndex++;
        %>

        <!-- Post Card -->
        <div class="post-card">
            <div class="d-flex align-items-center gap-3">
                <div class="profile-icon <%= profileColorClass %>"><%= userName.charAt(0) %></div>
                <div>
                    <h5 class="mb-0"><%= userName %></h5>
                    <small class="post-time">Posted on <%= createdAt %></small>
                </div>
            </div>
            <p class="post-content mt-3"><%= content %></p>
            
            <div class="d-flex gap-3">
                <form action="LikePostServlet" method="post">
                    <input type="hidden" name="postId" value="<%= postId %>">
                    <button type="submit" class="btn-like">
                        <i class="fas fa-thumbs-up"></i> Like
                    </button>
                </form>

                <% if (loggedInUser != null && loggedInUser.equals(userEmail)) { %>
                    <form action="DeletePostServlett" method="post">
                        <input type="hidden" name="postId" value="<%= postId %>">
                        <button type="submit" class="btn-delete">
                            <i class="fas fa-trash-alt"></i> Delete
                        </button>
                    </form>
                <% } %>
            </div>
        </div>

        <% 
                        }
                    }
                }
            } catch (Exception e) {
                out.println("<p class='text-danger'>Error: " + e.getMessage() + "</p>");
            }
        %>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>