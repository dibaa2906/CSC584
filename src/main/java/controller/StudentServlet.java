/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */package controller;

import bean.EventBean;
import dao.EventDiscoveryDAO;
import dao.EventRegistrationDAO;
import dao.FavouriteDAO;

import java.io.IOException;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 *
 * @author farraaleeya
 */
@WebServlet("/StudentServlet")
public class StudentServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        // Check student session
        HttpSession session = request.getSession(false);

        if (session == null
                || !Boolean.TRUE.equals(session.getAttribute("loggedIn"))
                || !"student".equals(session.getAttribute("role"))
                || session.getAttribute("userId") == null) {

            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // Retrieve student ID
        String studentID = (String) session.getAttribute("userId");

        // Retrieve selected action
        String action = request.getParameter("action");

        if (action == null || action.isEmpty()) {

            action = "dashboard";

        }

        EventDiscoveryDAO eventDAO = new EventDiscoveryDAO();

        EventRegistrationDAO registrationDAO
                = new EventRegistrationDAO();

        FavouriteDAO favouriteDAO = new FavouriteDAO();

        try {

            // Student Dashboard
            if ("dashboard".equals(action)) {

                request.setAttribute("registeredCount",
                        registrationDAO.getRegisteredCount(studentID));

                request.setAttribute("favouriteCount",
                        favouriteDAO.getFavouriteCount(studentID));

                request.setAttribute("completedCount",
                        registrationDAO.getCompletedCount(studentID));

                request.setAttribute("upcomingEvents",
                        registrationDAO.getUpcomingEvents(studentID));

                request.getRequestDispatcher("/Student/student-dashboard.jsp")
                        .forward(request, response);

                // Explore Events
            } else if ("events".equals(action)) {

                request.setAttribute("eventList",
                        eventDAO.getPublishedEvents());

                request.getRequestDispatcher("/Student/events.jsp")
                        .forward(request, response);

                // Event Details
            } else if ("details".equals(action)) {

                String eventID = request.getParameter("id");

                if (eventID == null || eventID.trim().isEmpty()) {

                    response.sendRedirect(request.getContextPath()
                            + "/StudentServlet?action=events");

                    return;

                }

                EventBean event = eventDAO.getEventById(eventID);

                if (event == null) {

                    response.sendError(
                            HttpServletResponse.SC_NOT_FOUND,
                            "Event not found.");

                    return;

                }

                String registrationStatus
                        = registrationDAO.getRegistrationStatus(
                                studentID, eventID);

                boolean isFavourite
                        = favouriteDAO.isFavourite(studentID, eventID);

                // Check event availability
                if (!"Published".equalsIgnoreCase(event.getEventStatus())
                        && registrationStatus == null
                        && !isFavourite) {

                    response.sendError(
                            HttpServletResponse.SC_NOT_FOUND,
                            "Event not found.");

                    return;

                }

                request.setAttribute("event", event);

                request.setAttribute("registrationStatus",
                        registrationStatus);

                request.setAttribute("isFavourite", isFavourite);

                setMessage(request);

                request.getRequestDispatcher("/Student/event-details.jsp")
                        .forward(request, response);

                // Registered Event History
            } else if ("tickets".equals(action)) {

                request.setAttribute("registeredEvents",
                        registrationDAO.getRegisteredEvents(studentID));

                request.setAttribute("registrationStatuses",
                        registrationDAO.getRegistrationStatuses(studentID));

                request.getRequestDispatcher("/Student/my-tickets.jsp")
                        .forward(request, response);

                // Favourite Events
            } else if ("favourites".equals(action)) {

                request.setAttribute("favouriteEvents",
                        favouriteDAO.getFavouriteEvents(studentID));

                setMessage(request);

                request.getRequestDispatcher("/Student/my-favourite.jsp")
                        .forward(request, response);

            } else {

                response.sendRedirect(request.getContextPath()
                        + "/StudentServlet?action=dashboard");

            }

        } catch (SQLException ex) {

            getServletContext().log("StudentServlet GET error", ex);

            throw new ServletException(
                    "Unable to load student information.", ex);

        }
    }

    // Display success or error messages
    private void setMessage(HttpServletRequest request) {

        String msg = request.getParameter("msg");

        if ("registered".equals(msg)) {

            request.setAttribute("message",
                    "Registration successful!");

        } else if ("waitlisted".equals(msg)) {

            request.setAttribute("message",
                    "Event is full. You have been added to the waitlist.");

        } else if ("alreadyRegistered".equals(msg)) {

            request.setAttribute("error",
                    "A registration for this event already exists.");

        } else if ("closed".equals(msg)) {

            request.setAttribute("error",
                    "Registration for this event is closed.");

        } else if ("saved".equals(msg)) {

            request.setAttribute("message",
                    "Event successfully added to My Interest!");

        } else if ("removed".equals(msg)) {

            request.setAttribute("message",
                    "Event removed from My Interest.");

        } else if ("notSaved".equals(msg)) {

            request.setAttribute("error",
                    "This event is not in your interests.");

        } else if ("notFound".equals(msg)
                || "failed".equals(msg)) {

            request.setAttribute("error",
                    "Unable to complete the request.");

        }
    }

}
