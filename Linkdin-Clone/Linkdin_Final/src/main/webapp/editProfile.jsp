<%@ page import="jakarta.servlet.http.HttpSession" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>Edit Profile</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f4f4f9;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            margin: 0;
        }
        .container {
            background: white;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.2);
            width: 350px;
            text-align: center;
        }
        h2 {
            color: #333;
        }
        label {
            font-weight: bold;
            display: block;
            margin-top: 10px;
            text-align: left;
        }
        input, textarea {
            width: 100%;
            padding: 8px;
            margin-top: 5px;
            border: 1px solid #ccc;
            border-radius: 5px;
            font-size: 14px;
        }
        textarea {
            resize: none;
            height: 80px;
        }
        button {
            background: #28a745;
            color: white;
            padding: 10px;
            width: 100%;
            border: none;
            border-radius: 5px;
            margin-top: 15px;
            cursor: pointer;
            font-size: 16px;
        }
        button:hover {
            background: #218838;
        }
        .profile-pic {
            width: 100px;
            height: 100px;
            border-radius: 50%;
            object-fit: cover;
            margin-bottom: 10px;
            border: 3px solid #ddd;
        }
    </style>
</head>
<body>
    <div class="container">
        <h2>Edit Profile</h2>
        
        <% String profilePic = (String) session.getAttribute("profilePicUrl"); %>
        <% if (profilePic != null && !profilePic.isEmpty()) { %>
            <img src="<%= profilePic %>" class="profile-pic" alt="Profile Picture">
        <% } else { %>
            <img src="default-profile.png" class="profile-pic" alt="Default Profile">
        <% } %>
        
        <form action="EditProfileServlet" method="post" enctype="multipart/form-data">
            <label>Full Name:</label>
            <input type="text" name="name" value="<%= session.getAttribute("userName") %>" required>
            
            <label>Bio:</label>
            <textarea name="bio"><%= session.getAttribute("bio") != null ? session.getAttribute("bio") : "" %></textarea>
            
            <label>Profile Picture:</label>
            <input type="file" name="profilePicture">
            
            <button type="submit">Save Changes</button>
        </form>
    </div>
</body>
</html>