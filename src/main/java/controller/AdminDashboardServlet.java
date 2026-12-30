
package controller;

import dao.AdminDashboardDAO;
import dao.OrganizerDAO;

import java.io.IOException;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/AdminDashboardServlet")
public class AdminDashboardServlet extends HttpServlet {

    private final AdminDashboardDAO dashboardDAO =
            new AdminDashboardDAO();

    private final OrganizerDAO organizerDAO =
            new OrganizerDAO();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        // Check System Admin login
        HttpSession session = request.getSession(false);

        if (session == null
                || !Boolean.TRUE.equals(
                        session.getAttribute("loggedIn"))
                || !"admin".equals(
                        session.getAttribute("role"))) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        try {

            // Retrieve real statistics from Derby
            request.setAttribute(
                    "totalOrganizers",
                    dashboardDAO.getTotalOrganizers());

            request.setAttribute(
                    "publishedEvents",
                    dashboardDAO.getPublishedEvents());

            request.setAttribute(
                    "organizersWithoutAccess",
                    dashboardDAO.getOrganizersWithoutAccess());

            // Retrieve organizer information
            request.setAttribute(
                    "organizerList",
                    organizerDAO.getAllOrganizers());

            // Open Admin Dashboard
            request.getRequestDispatcher(
                    "/admin/admin-dashboard.jsp")
                    .forward(request, response);

        } catch (SQLException e) {

            throw new ServletException(
                    "Unable to retrieve dashboard information.", e);
        }
    }
}
