/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dao;

import bean.EventBean;
import util.DBConnection;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

public class EventRegistrationDAO {

    // Retrieve student registration status
    public String getRegistrationStatus(String studentID,
            String eventID) throws SQLException {

        try (Connection conn = DBConnection.getConnection()) {

            return getRegistrationStatus(conn, studentID, eventID);

        }
    }

    private String getRegistrationStatus(Connection conn,
            String studentID, String eventID) throws SQLException {

        String sql = "SELECT registrationStatus "
                + "FROM EVENT_REGISTRATION "
                + "WHERE studentID = ? AND eventID = ? "
                + "ORDER BY registrationDate DESC";

        try (PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, studentID);
            ps.setString(2, eventID);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    return rs.getString("registrationStatus");

                }
            }
        }

        return null;
    }

    // Count total registered events
    public int getRegisteredCount(String studentID)
            throws SQLException {

        String sql = "SELECT COUNT(DISTINCT eventID) "
                + "FROM EVENT_REGISTRATION "
                + "WHERE studentID = ? "
                + "AND UPPER(registrationStatus) = 'REGISTERED'";

        return getCountByStudent(sql, studentID);
    }

    // Count completed events
    public int getCompletedCount(String studentID)
            throws SQLException {

        String sql = "SELECT COUNT(DISTINCT e.eventID) "
                + "FROM EVENT_REGISTRATION r "
                + "INNER JOIN EVENT e ON r.eventID = e.eventID "
                + "WHERE r.studentID = ? "
                + "AND UPPER(r.registrationStatus) = 'REGISTERED' "
                + "AND UPPER(e.eventStatus) <> 'CANCELLED' "
                + "AND (e.eventDate < CURRENT_DATE "
                + "OR UPPER(e.eventStatus) = 'COMPLETED')";

        return getCountByStudent(sql, studentID);
    }

    // Retrieve count by student ID
    private int getCountByStudent(String sql, String studentID)
            throws SQLException {

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, studentID);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    return rs.getInt(1);

                }
            }
        }

        return 0;
    }

    // Retrieve upcoming registered events
    public ArrayList<EventBean> getUpcomingEvents(String studentID)
            throws SQLException {

        String sql = "SELECT e.*, o.organizerName "
                + "FROM EVENT e "
                + "INNER JOIN ORGANIZER o "
                + "ON e.organizerID = o.organizerID "
                + "WHERE EXISTS "
                + "(SELECT 1 FROM EVENT_REGISTRATION r "
                + "WHERE r.eventID = e.eventID "
                + "AND r.studentID = ? "
                + "AND UPPER(r.registrationStatus) = 'REGISTERED') "
                + "AND UPPER(e.eventStatus) = 'PUBLISHED' "
                + "AND e.eventDate >= CURRENT_DATE "
                + "ORDER BY e.eventDate ASC";

        return getEventList(sql, studentID);
    }

    // Retrieve all registered events
    public ArrayList<EventBean> getRegisteredEvents(String studentID)
            throws SQLException {

        String sql = "SELECT e.*, o.organizerName "
                + "FROM EVENT e "
                + "INNER JOIN ORGANIZER o "
                + "ON e.organizerID = o.organizerID "
                + "WHERE EXISTS "
                + "(SELECT 1 FROM EVENT_REGISTRATION r "
                + "WHERE r.eventID = e.eventID "
                + "AND r.studentID = ?) "
                + "ORDER BY e.eventDate DESC";

        return getEventList(sql, studentID);
    }

    // Retrieve event information
    private ArrayList<EventBean> getEventList(String sql,
            String studentID) throws SQLException {

        ArrayList<EventBean> eventList =
                new ArrayList<EventBean>();

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, studentID);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    eventList.add(EventDiscoveryDAO.mapEvent(rs));

                }
            }
        }

        return eventList;
    }

    // Retrieve registration statuses
    public Map<String, String> getRegistrationStatuses(
            String studentID) throws SQLException {

        Map<String, String> statuses =
                new HashMap<String, String>();

        String sql = "SELECT eventID, registrationStatus "
                + "FROM EVENT_REGISTRATION "
                + "WHERE studentID = ? "
                + "ORDER BY registrationDate ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, studentID);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {

                    statuses.put(
                            rs.getString("eventID"),
                            rs.getString("registrationStatus"));

                }
            }
        }

        return statuses;
    }

    // Register student for selected event
    public String registerEvent(String studentID, String eventID)
            throws SQLException {

        try (Connection conn = DBConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {

                // Lock event during registration process
                String lockSql = "UPDATE EVENT "
                        + "SET participantLimit = participantLimit "
                        + "WHERE eventID = ?";

                try (PreparedStatement ps =
                        conn.prepareStatement(lockSql)) {

                    ps.setString(1, eventID);

                    if (ps.executeUpdate() != 1) {

                        conn.rollback();
                        return "notFound";

                    }
                }

                // Check event information
                String eventSql = "SELECT eventStatus, eventDate, "
                        + "registrationDeadline, participantLimit "
                        + "FROM EVENT WHERE eventID = ?";

                int capacity;

                try (PreparedStatement ps =
                        conn.prepareStatement(eventSql)) {

                    ps.setString(1, eventID);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (!rs.next()) {

                            conn.rollback();
                            return "notFound";

                        }

                        Date today =
                                Date.valueOf(LocalDate.now());

                        Date eventDate =
                                rs.getDate("eventDate");

                        Date deadline =
                                rs.getDate("registrationDeadline");

                        capacity = rs.getInt("participantLimit");

                        // Check event status and registration deadline
                        if (!"Published".equalsIgnoreCase(
                                rs.getString("eventStatus"))
                                || eventDate == null
                                || eventDate.before(today)
                                || deadline == null
                                || deadline.before(today)
                                || capacity <= 0) {

                            conn.rollback();
                            return "closed";

                        }
                    }
                }

                // Check duplicate registration
                String duplicateSql =
                        "SELECT COUNT(*) FROM EVENT_REGISTRATION "
                        + "WHERE studentID = ? AND eventID = ?";

                try (PreparedStatement ps =
                        conn.prepareStatement(duplicateSql)) {

                    ps.setString(1, studentID);
                    ps.setString(2, eventID);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (rs.next() && rs.getInt(1) > 0) {

                            conn.rollback();
                            return "alreadyRegistered";

                        }
                    }
                }

                // Count registered participants
                int registered = 0;

                String countSql =
                        "SELECT COUNT(*) FROM EVENT_REGISTRATION "
                        + "WHERE eventID = ? "
                        + "AND UPPER(registrationStatus) = 'REGISTERED'";

                try (PreparedStatement ps =
                        conn.prepareStatement(countSql)) {

                    ps.setString(1, eventID);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (rs.next()) {

                            registered = rs.getInt(1);

                        }
                    }
                }

                // Determine registration status
                String status = registered < capacity
                        ? "Registered" : "Waitlisted";

                // Generate registration ID
                String registrationID = "RG"
                        + UUID.randomUUID().toString()
                                .replace("-", "")
                                .substring(0, 28);

                // Insert registration into database
                String insertSql =
                        "INSERT INTO EVENT_REGISTRATION "
                        + "(registrationID, studentID, eventID, "
                        + "registrationDate, registrationStatus, "
                        + "attendanceStatus) "
                        + "VALUES (?, ?, ?, CURRENT_TIMESTAMP, ?, ?)";

                try (PreparedStatement ps =
                        conn.prepareStatement(insertSql)) {

                    ps.setString(1, registrationID);
                    ps.setString(2, studentID);
                    ps.setString(3, eventID);
                    ps.setString(4, status);
                    ps.setString(5, "Pending");

                    if (ps.executeUpdate() != 1) {

                        conn.rollback();
                        return "failed";

                    }
                }

                conn.commit();

                return "Registered".equals(status)
                        ? "registered" : "waitlisted";

            } catch (SQLException | RuntimeException ex) {

                conn.rollback();
                throw ex;

            } finally {

                conn.setAutoCommit(true);

            }
        }
    }
}
