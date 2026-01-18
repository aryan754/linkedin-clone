<%@ page import="jakarta.servlet.http.HttpSession, java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LinkedIn Home</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</head>
<body>
    <%
        HttpSession sessionUser = request.getSession(false);
        String userName = (sessionUser != null) ? (String) sessionUser.getAttribute("userName") : null;
        String userEmail = (sessionUser != null) ? (String) sessionUser.getAttribute("userEmail") : null;

        if (userName == null || userEmail == null) {
            response.sendRedirect("index.html");
            return;
        }
    %>

  <nav class="navbar navbar-expand-lg sticky-top shadow-lg" style="background: linear-gradient(90deg, #007bff, #6610f2);">
    <div class="container">
        <a class="navbar-brand text-white fw-bold" href="#">
            <img src="https://tse3.mm.bing.net/th?id=OIP.7y88DqLREW8ApbxWuMBmzgHaEo&pid=Api&P=0&h=180" 
                 alt="Logo" width="130" height="80" class="d-inline-block align-text-top rounded">
        </a>

        <button class="navbar-toggler text-white" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse justify-content-end" id="navbarNav">
            <ul class="navbar-nav">
                <li class="nav-item me-3">
                    <a class="nav-link text-white fw-semibold" href="discover.html">Discover</a>
                </li>
                <li class="nav-item me-3">
                    <a class="nav-link text-white fw-semibold" href="people.html">People</a>
                </li>
                <li class="nav-item me-3">
                    <a class="nav-link text-white fw-semibold" href="learning.html">Learning</a>
                </li>
                <li class="nav-item me-3">
                    <a class="nav-link text-white fw-semibold" href="job.html">Jobs</a>
                </li>
                
            </ul>

            <a href="LogoutServlet">
                <button class="btn btn-outline-light rounded-pill px-4 py-2 fw-bold shadow-lg">Log Out</button>
            </a>
        </div>
    </div>
</nav>


    <div class="container mt-4">
        <div class="card">
            <div class="card-header bg-primary text-white">User Profile</div>
            <div class="card-body">
                <h5>Hello, <%= userName %>!</h5>
                <p>Email: <%= userEmail %></p>
            </div>
        </div>
        
        <div class="card mt-4">
    <div class="card-header bg-primary text-white">User Profile</div>
    <div class="card-body text-center">
        <img src="<%= (userEmail != null) ? "uploads/" + userEmail + ".jpg" : "uploads/default.jpg" %>" 
             class="rounded-circle" width="100" height="100" alt="Profile Picture">
        <h5 class="mt-3"><%= userName %></h5>
        <p>Email: <%= userEmail %></p>
        <p><strong>Bio:</strong> <%= sessionUser.getAttribute("bio") != null ? sessionUser.getAttribute("bio") : "No bio added" %></p>
        <a href="editProfile.jsp" class="btn btn-outline-primary">Edit Profile</a>
    </div>
</div>
        

        <div class="mt-4">
            <a href="posts.jsp" class="btn btn-primary">Create Post</a>
            <a href="displayPosts.jsp" class="btn btn-outline-primary">See Posts</a>
        </div>

        <h3 class="mt-4">Recent Posts</h3>
        <%
            String DB_URL = "jdbc:mysql://localhost:3336/linkedins";
            String DB_USERNAME = "root";
            String DB_PASSWORD = "Satej@123";
            try (Connection conn = DriverManager.getConnection(DB_URL, DB_USERNAME, DB_PASSWORD)) {
                String query = "SELECT * FROM posts ORDER BY created_at DESC";
                try (PreparedStatement pst = conn.prepareStatement(query);
                     ResultSet rs = pst.executeQuery()) {
                    while (rs.next()) {
                        int postId = rs.getInt("id");
                        String postUserName = rs.getString("user_name");
                        String postContent = rs.getString("content");
                        Timestamp createdAt = rs.getTimestamp("created_at");
                        
                        String likeQuery = "SELECT COUNT(*) FROM likes WHERE post_id = ?";
                        int likeCount = 0;
                        try (PreparedStatement likePst = conn.prepareStatement(likeQuery)) {
                            likePst.setInt(1, postId);
                            try (ResultSet likeRs = likePst.executeQuery()) {
                                if (likeRs.next()) {
                                    likeCount = likeRs.getInt(1);
                                }
                            }
                        }

                        String likedUsersQuery = "SELECT user_name FROM likes WHERE post_id = ?";
                        StringBuilder likedUsers = new StringBuilder();
                        try (PreparedStatement usersPst = conn.prepareStatement(likedUsersQuery)) {
                            usersPst.setInt(1, postId);
                            try (ResultSet usersRs = usersPst.executeQuery()) {
                                while (usersRs.next()) {
                                    if (likedUsers.length() > 0) likedUsers.append(", ");
                                    likedUsers.append(usersRs.getString("user_name"));
                                }
                            }
                        }
        %>
        <div class="card mt-3">
            <div class="card-body">
                <h5 class="card-title"><%= postUserName %></h5>
                <p class="card-text"><%= postContent %></p>
                <small class="text-muted">Posted on <%= createdAt %></small>
                <p class="text-muted">Likes: <%= likeCount %></p>
                <% if (likedUsers.length() > 0) { %>
                    <p class="text-muted">Liked by: <%= likedUsers %></p>
                <% } %>
                <form action="LikePostServlet" method="post" class="d-inline">
                    <input type="hidden" name="postId" value="<%= postId %>">
                    <button type="submit" class="btn btn-outline-primary btn-sm">Like</button>
                </form>
                <% if (userEmail.equals(rs.getString("user_email"))) { %>
                    <form action="DeletePostServlett" method="post" class="d-inline">
                        <input type="hidden" name="postId" value="<%= postId %>">
                        <button type="submit" class="btn btn-outline-danger btn-sm">Delete</button>
                    </form>
                <% } %>
            </div>
        </div>
        <%
                    }
                }
            } catch (Exception e) {
                out.println("<p>Error: " + e.getMessage() + "</p>");
            }
        %>
    </div>
</body>
</html>