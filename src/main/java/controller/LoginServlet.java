package controller;

import dao.LoginDAO;
import dao.LoginDAO.LoginAccount;

import java.io.IOException;
import java.sql.SQLException;
import java.security.GeneralSecurityException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String role = request.getParameter("role");
        String loginId = request.getParameter("loginId");
        String password = request.getParameter("password");

        if (role == null || loginId == null
                || password == null
                || loginId.trim().isEmpty()
                || password.isEmpty()) {

            showError(request, response,
                    "Please enter your login details.");
            return;
        }

        loginId = loginId.trim();

        try {
            LoginDAO loginDAO = new LoginDAO();

            LoginAccount account = loginDAO.authenticate(
                    role, loginId, password);

            if (account == null) {

                showError(request, response,
                        "Invalid login details or access denied.");
                return;
            }

            HttpSession oldSession = request.getSession(false);

            if (oldSession != null) {
                oldSession.invalidate();
            }

            HttpSession session = request.getSession(true);

            session.setAttribute("loggedIn", true);
            session.setAttribute("userId", account.getUserId());
            session.setAttribute("userName", account.getUserName());
            session.setAttribute("role", account.getRole());

            session.setMaxInactiveInterval(30 * 60);

            if ("student".equals(role)) {

                response.sendRedirect(request.getContextPath()
                        + "/StudentServlet?action=dashboard");

            } else if ("organizer".equals(role)) {

                response.sendRedirect(request.getContextPath()
                        + "/EventServlet?action=dashboard");
                
            } else if ("admin".equals(role)) {

                response.sendRedirect(request.getContextPath()
                        + "/AdminDashboardServlet");
            }

        } catch (SQLException | GeneralSecurityException ex) {

            getServletContext().log("Login error", ex);

            showError(request, response,
                    "Login is temporarily unavailable.");
        }
    }

    private void showError(HttpServletRequest request,
            HttpServletResponse response, String message)
            throws ServletException, IOException {

        request.setAttribute("error", message);

        request.getRequestDispatcher("/login.jsp")
                .forward(request, response);
    }
}
