
package controller;

import bean.OrganizerBean;
import dao.OrganizerDAO;
import dao.StudentDAO;
import util.PasswordUtil;

import java.io.IOException;
import java.sql.SQLException;
import java.util.UUID;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/AdminServlet")
public class AdminServlet extends HttpServlet {

    private final OrganizerDAO organizerDAO = new OrganizerDAO();
    private final StudentDAO studentDAO = new StudentDAO();

    // Check whether the user is System Admin
    private boolean isAdmin(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        return session != null
                && Boolean.TRUE.equals(
                        session.getAttribute("loggedIn"))
                && "admin".equals(
                        session.getAttribute("role"));
    }

    // Display Manage Users page
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        if (!isAdmin(request)) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        displayUsers(request, response);
    }

    // Handle organizer account actions
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        if (!isAdmin(request)) {
            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "System Admin access required.");
            return;
        }

        String action = request.getParameter("action");

        try {

            // Add a new organizer account
            if ("add".equals(action)) {

                String organizerName =
                        request.getParameter("organizerName");

                String organizerType =
                        request.getParameter("organizerType");

                String organizerEmail =
                        request.getParameter("organizerEmail");

                String organizerPassword =
                        request.getParameter("organizerPassword");

                if (organizerName == null
                        || organizerName.trim().isEmpty()
                        || organizerType == null
                        || organizerType.trim().isEmpty()
                        || organizerEmail == null
                        || organizerEmail.trim().isEmpty()
                        || organizerPassword == null
                        || organizerPassword.length() < 8) {

                    request.setAttribute("error",
                            "Please complete all fields. "
                            + "Password must contain at least "
                            + "8 characters.");

                    displayUsers(request, response);
                    return;
                }

                organizerEmail = organizerEmail.trim();

                if (!organizerEmail.matches(
                        "^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {

                    request.setAttribute("error",
                            "Please enter a valid organizer email.");

                    displayUsers(request, response);
                    return;
                }

                // Create organizer information
                OrganizerBean organizer = new OrganizerBean();

                String organizerID = "ORG"
                        + UUID.randomUUID().toString()
                                .replace("-", "")
                                .substring(0, 12)
                                .toUpperCase();

                organizer.setOrganizerID(organizerID);

                organizer.setOrganizerName(
                        organizerName.trim());

                organizer.setOrganizerType(
                        organizerType.trim());

                organizer.setOrganizerEmail(
                        organizerEmail);

                // Hash organizer password before saving
                organizer.setOrganizerPassword(
                        PasswordUtil.hashPassword(
                                organizerPassword));

                // Access must be granted by System Admin
                organizer.setAccessStatus("Revoked");

                boolean added =
                        organizerDAO.addOrganizer(organizer);

                if (added) {
                    response.sendRedirect(
                            request.getContextPath()
                            + "/AdminServlet?success=added");
                    return;
                }

            // Grant or revoke organizer access
            } else if ("grant".equals(action)
                    || "revoke".equals(action)) {

                String organizerID =
                        request.getParameter("organizerID");

                if (organizerID == null
                        || organizerID.trim().isEmpty()) {

                    request.setAttribute("error",
                            "Please select an organizer.");

                    displayUsers(request, response);
                    return;
                }

                String accessStatus =
                        "grant".equals(action)
                                ? "Granted" : "Revoked";

                boolean updated =
                        organizerDAO.updateAccessStatus(
                                organizerID, accessStatus);

                if (updated) {
                    response.sendRedirect(
                            request.getContextPath()
                            + "/AdminServlet?success="
                            + action);
                    return;
                }

            } else {

                response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST,
                        "Invalid action.");
                return;
            }

            request.setAttribute("error",
                    "Unable to complete the requested action.");

            displayUsers(request, response);

        } catch (SQLException e) {

            if ("23505".equals(e.getSQLState())) {

                request.setAttribute("error",
                        "An organizer with this ID or "
                        + "email already exists.");

                displayUsers(request, response);
                return;
            }

            throw new ServletException(
                    "Database error while managing users.", e);

        } catch (Exception e) {

            throw new ServletException(
                    "Error while managing users.", e);
        }
    }

    // Retrieve Student and Organizer accounts
    private void displayUsers(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        try {

            // Retrieve registered students
            request.setAttribute(
                    "studentList",
                    studentDAO.getAllStudents());

            // Retrieve organizer accounts
            request.setAttribute(
                    "organizerList",
                    organizerDAO.getAllOrganizers());

            // Display both lists in Manage Users
            request.getRequestDispatcher(
                    "/admin/manage-users.jsp")
                    .forward(request, response);

        } catch (SQLException e) {

            throw new ServletException(
                    "Unable to retrieve user accounts.", e);
        }
    }
}
