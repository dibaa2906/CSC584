/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.EventRegistrationDAO;

import java.io.IOException;
import java.net.URLEncoder;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/RegistrationServlet")
public class RegistrationServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // Check student session
        HttpSession session = request.getSession(false);

        if (session == null
                || !Boolean.TRUE.equals(session.getAttribute("loggedIn"))
                || !"student".equals(session.getAttribute("role"))
                || session.getAttribute("userId") == null) {

            response.sendRedirect(request.getContextPath() + "/login.jsp");

            return;

        }

        // Retrieve student ID and event ID
        String studentID
                = (String) session.getAttribute("userId");

        String eventID = request.getParameter("eventID");

        String action = request.getParameter("action");

        // Validate registration request
        if (!"register".equals(action)
                || eventID == null
                || eventID.trim().isEmpty()) {

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid registration request.");

            return;

        }

        EventRegistrationDAO registrationDAO
                = new EventRegistrationDAO();

        String result;

        try {

            // Register student for selected event
            result = registrationDAO.registerEvent(
                    studentID, eventID);

        } catch (SQLException ex) {

            getServletContext().log(
                    "RegistrationServlet error", ex);

            result = "failed";

        }

        // Check if event exists
        if ("notFound".equals(result)) {

            response.sendError(
                    HttpServletResponse.SC_NOT_FOUND,
                    "Event not found.");

            return;

        }

        // Redirect back to Event Details
        response.sendRedirect(request.getContextPath()
                + "/StudentServlet?action=details&id="
                + URLEncoder.encode(eventID, "UTF-8")
                + "&msg=" + result);
    }
}
