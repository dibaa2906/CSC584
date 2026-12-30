package controller;

import dao.AttendanceDAO;
import dao.AttendanceDAO.AttendanceRecord;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/AttendanceServlet")
public class AttendanceServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedIn") == null
                || !"organizer".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String eventID = request.getParameter("eventID");
        if (eventID == null || eventID.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/EventServlet?action=list");
            return;
        }

        try {
            AttendanceDAO dao = new AttendanceDAO();
            List<AttendanceRecord> attendanceList = dao.getAttendanceByEvent(eventID);
            request.setAttribute("eventID", eventID);
            request.setAttribute("attendanceList", attendanceList);
            request.getRequestDispatcher("/organizer/attendance.jsp").forward(request, response);
        } catch (SQLException ex) {
            getServletContext().log("Error loading attendance", ex);
            request.setAttribute("error", "Unable to load attendance records.");
            request.getRequestDispatcher("/organizer/attendance.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loggedIn") == null
                || !"organizer".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String registrationID = request.getParameter("registrationID");
        String status = request.getParameter("attendanceStatus");
        String eventID = request.getParameter("eventID");

        try {
            AttendanceDAO dao = new AttendanceDAO();
            if (registrationID != null && status != null) {
                dao.updateAttendanceStatus(registrationID, status);
            }
        } catch (SQLException ex) {
            getServletContext().log("Error updating attendance", ex);
        }

        response.sendRedirect(request.getContextPath() + "/AttendanceServlet?eventID=" + eventID);
    }
}