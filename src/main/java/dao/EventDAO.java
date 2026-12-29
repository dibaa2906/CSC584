package dao;

import bean.EventBean;
import util.DBConnection;

import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Time;
import java.util.ArrayList;
import java.util.UUID;

public class EventDAO {

    // Display all events created by a specific organizer
    public ArrayList<EventBean> getEventsByOrganizer(String organizerID)
            throws SQLException {

        ArrayList<EventBean> eventList = new ArrayList<EventBean>();

        String sql = "SELECT e.*, o.organizerName "
                + "FROM EVENT e "
                + "INNER JOIN ORGANIZER o ON e.organizerID = o.organizerID "
                + "WHERE e.organizerID = ? "
                + "ORDER BY e.eventDate DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, organizerID);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    eventList.add(mapEvent(rs));
                }
            }
        }

        return eventList;
    }

    // Get a single event by eventID and organizerID
    public EventBean getEventById(String eventID, String organizerID)
            throws SQLException {

        String sql = "SELECT e.*, o.organizerName "
                + "FROM EVENT e "
                + "INNER JOIN ORGANIZER o ON e.organizerID = o.organizerID "
                + "WHERE e.eventID = ? AND e.organizerID = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, eventID);
            ps.setString(2, organizerID);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapEvent(rs);
                }
            }
        }

        return null;
    }

    // Create a new event
    public boolean createEvent(EventBean event) throws SQLException {

        String eventID = "EV" + UUID.randomUUID().toString()
                .replace("-", "").substring(0, 6).toUpperCase();

        String sql = "INSERT INTO EVENT "
                + "(eventID, organizerID, eventTitle, eventDesc, eventCategory, "
                + "eventDate, eventTime, eventLocation, eventStatus, "
                + "participantLimit, registrationDeadline) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, eventID);
            ps.setString(2, event.getOrganizerID());
            ps.setString(3, event.getEventTitle());
            ps.setString(4, event.getEventDesc());
            ps.setString(5, event.getEventCategory());
            ps.setDate(6, event.getEventDate());
            ps.setTime(7, event.getEventTime());
            ps.setString(8, event.getEventLocation());
            ps.setString(9, "Published");
            ps.setInt(10, event.getParticipantLimit());
            ps.setDate(11, event.getRegistrationDeadline());

            return ps.executeUpdate() > 0;
        }
    }

    // Update an existing event
    public boolean updateEvent(EventBean event) throws SQLException {

        String sql = "UPDATE EVENT "
                + "SET eventTitle = ?, eventDesc = ?, eventCategory = ?, "
                + "eventDate = ?, eventTime = ?, eventLocation = ?, "
                + "participantLimit = ?, registrationDeadline = ? "
                + "WHERE eventID = ? AND organizerID = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, event.getEventTitle());
            ps.setString(2, event.getEventDesc());
            ps.setString(3, event.getEventCategory());
            ps.setDate(4, event.getEventDate());
            ps.setTime(5, event.getEventTime());
            ps.setString(6, event.getEventLocation());
            ps.setInt(7, event.getParticipantLimit());
            ps.setDate(8, event.getRegistrationDeadline());
            ps.setString(9, event.getEventID());
            ps.setString(10, event.getOrganizerID());

            return ps.executeUpdate() > 0;
        }
    }

    // Cancel an event (soft update status to Cancelled)
    public boolean cancelEvent(String eventID, String organizerID)
            throws SQLException {

        String sql = "UPDATE EVENT "
                + "SET eventStatus = 'Cancelled' "
                + "WHERE eventID = ? AND organizerID = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, eventID);
            ps.setString(2, organizerID);

            return ps.executeUpdate() > 0;
        }
    }

    // Count total events for organizer
    public int getTotalEventsByOrganizer(String organizerID)
            throws SQLException {
        return getCountByOrganizer(
                "SELECT COUNT(*) FROM EVENT WHERE organizerID = ?",
                organizerID);
    }

    // Count ongoing/published events for organizer
    public int getOngoingEventsByOrganizer(String organizerID)
            throws SQLException {
        return getCountByOrganizer(
                "SELECT COUNT(*) FROM EVENT "
                + "WHERE organizerID = ? AND UPPER(eventStatus) = 'PUBLISHED'",
                organizerID);
    }

    // Count completed events for organizer
    public int getCompletedEventsByOrganizer(String organizerID)
            throws SQLException {
        return getCountByOrganizer(
                "SELECT COUNT(*) FROM EVENT "
                + "WHERE organizerID = ? AND UPPER(eventStatus) = 'COMPLETED'",
                organizerID);
    }

    private int getCountByOrganizer(String sql, String organizerID)
            throws SQLException {
        int total = 0;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, organizerID);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    total = rs.getInt(1);
                }
            }
        }
        return total;
    }

    private EventBean mapEvent(ResultSet rs) throws SQLException {
        EventBean event = new EventBean();
        event.setEventID(rs.getString("eventID"));
        event.setOrganizerID(rs.getString("organizerID"));
        event.setOrganizerName(rs.getString("organizerName"));
        event.setEventTitle(rs.getString("eventTitle"));
        event.setEventDesc(rs.getString("eventDesc"));
        event.setEventCategory(rs.getString("eventCategory"));
        event.setEventDate(rs.getDate("eventDate"));
        event.setEventTime(rs.getTime("eventTime"));
        event.setEventLocation(rs.getString("eventLocation"));
        event.setEventStatus(rs.getString("eventStatus"));
        event.setParticipantLimit(rs.getInt("participantLimit"));
        event.setRegistrationDeadline(rs.getDate("registrationDeadline"));
        return event;
    }
}