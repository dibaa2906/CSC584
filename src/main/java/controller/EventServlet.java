package controller;

import bean.EventBean;
import dao.EventDAO;

import java.io.IOException;
import java.sql.Date;
import java.sql.SQLException;
import java.sql.Time;
import java.util.ArrayList;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/EventServlet")
public class EventServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null
                || !Boolean.TRUE.equals(session.getAttribute("loggedIn"))
                || !"organizer".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String organizerID = (String) session.getAttribute("userId");
        String action = request.getParameter("action");
        if (action == null || action.isEmpty()) {
            action = "list";
        }

        EventDAO eventDAO = new EventDAO();

        try {
            if ("dashboard".equals(action)) {
                request.setAttribute("totalEvents",
                        eventDAO.getTotalEventsByOrganizer(organizerID));
                request.setAttribute("ongoingEvents",
                        eventDAO.getOngoingEventsByOrganizer(organizerID));
                request.setAttribute("completedEvents",
                        eventDAO.getCompletedEventsByOrganizer(organizerID));

                request.getRequestDispatcher("/organizer/organizer-dashboard.jsp")
                        .forward(request, response);

            } else if ("edit".equals(action)) {
                String eventID = request.getParameter("id");
                EventBean event = eventDAO.getEventById(eventID, organizerID);
                if (event == null) {
                    response.sendRedirect(request.getContextPath()
                            + "/EventServlet?action=list");
                    return;
                }
                request.setAttribute("event", event);
                request.getRequestDispatcher("/organizer/event-form.jsp")
                        .forward(request, response);

            } else {
                // Default: list all events for manage-events.jsp
                ArrayList<EventBean> eventList =
                        eventDAO.getEventsByOrganizer(organizerID);
                request.setAttribute("eventList", eventList);
                request.getRequestDispatcher("/organizer/manage-events.jsp")
                        .forward(request, response);
            }

        } catch (SQLException ex) {
            getServletContext().log("EventServlet GET error", ex);
            request.setAttribute("error", "Unable to load events right now.");
            request.getRequestDispatcher("/organizer/manage-events.jsp")
                    .forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null
                || !Boolean.TRUE.equals(session.getAttribute("loggedIn"))
                || !"organizer".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String organizerID = (String) session.getAttribute("userId");
        String action = request.getParameter("action");
        EventDAO eventDAO = new EventDAO();

        try {
            if ("cancel".equals(action)) {
                String eventID = request.getParameter("eventID");
                eventDAO.cancelEvent(eventID, organizerID);
                response.sendRedirect(request.getContextPath()
                        + "/EventServlet?action=list&msg=cancelled");
                return;
            }

            // Create or Update Event
            String eventID = request.getParameter("eventID");
            String title = request.getParameter("title");
            String description = request.getParameter("description");
            String category = request.getParameter("category");
            String location = request.getParameter("location");
            String dateStr = request.getParameter("date");
            String timeStr = request.getParameter("time");
            String capacityStr = request.getParameter("capacity");
            String deadlineStr = request.getParameter("deadline");

            // Ensure time format is HH:mm:ss for java.sql.Time.valueOf
            if (timeStr != null && timeStr.length() == 5) {
                timeStr = timeStr + ":00";
            }

            EventBean event = new EventBean();
            event.setOrganizerID(organizerID);
            event.setEventTitle(title.trim());
            event.setEventDesc(description.trim());
            event.setEventCategory(category);
            event.setEventLocation(location.trim());
            event.setEventDate(Date.valueOf(dateStr));
            event.setEventTime(Time.valueOf(timeStr));
            event.setParticipantLimit(Integer.parseInt(capacityStr));
            event.setRegistrationDeadline(Date.valueOf(deadlineStr));

            if (eventID != null && !eventID.trim().isEmpty()) {
                event.setEventID(eventID.trim());
                eventDAO.updateEvent(event);
                response.sendRedirect(request.getContextPath()
                        + "/EventServlet?action=list&msg=updated");
            } else {
                eventDAO.createEvent(event);
                response.sendRedirect(request.getContextPath()
                        + "/EventServlet?action=list&msg=created");
            }

        } catch (SQLException | IllegalArgumentException ex) {
            getServletContext().log("EventServlet POST error", ex);
            request.setAttribute("error", "Failed to save event. Please check your inputs.");
            request.getRequestDispatcher("/organizer/event-form.jsp")
                    .forward(request, response);
        }
    }
}