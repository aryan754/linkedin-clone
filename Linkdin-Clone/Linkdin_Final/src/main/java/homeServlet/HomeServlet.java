package homeServlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/HomeServlet")
public class HomeServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Get the user session
        HttpSession session = request.getSession();
        String userName = (String) session.getAttribute("userName");
        String userEmail = (String) session.getAttribute("userEmail");

        if (userName == null || userEmail == null) {
            response.sendRedirect("index.html"); // Redirect to login page if no session
        } else {
            request.setAttribute("userName", userName);
            request.setAttribute("userEmail", userEmail);
            request.getRequestDispatcher("Home.jsp").forward(request, response);
        }
    }
}
