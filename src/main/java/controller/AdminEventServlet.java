package controller;

import dao.AdminEventDAO;

import java.io.IOException;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/AdminEventServlet")
public class AdminEventServlet extends HttpServlet {

    private final AdminEventDAO adminEventDAO =
            new AdminEventDAO();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        // Check System Admin session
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

            // Get all events from Derby
            request.setAttribute(
                    "eventList",
                    adminEventDAO.getAllEvents());

            // Get event statistics
            request.setAttribute(
                    "totalEvents",
                    adminEventDAO.getTotalEvents());

            request.setAttribute(
                    "publishedEvents",
                    adminEventDAO.getPublishedEvents());

            request.setAttribute(
                    "completedEvents",
                    adminEventDAO.getCompletedEvents());

            request.setAttribute(
                    "cancelledEvents",
                    adminEventDAO.getCancelledEvents());

            // Display Monitor Events JSP
            request.getRequestDispatcher(
                    "/admin/admin-events.jsp")
                    .forward(request, response);

        } catch (SQLException e) {

            throw new ServletException(
                    "Unable to retrieve event information.",
                    e);
        }
    }
}
