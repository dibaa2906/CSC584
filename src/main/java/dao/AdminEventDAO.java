package dao;

import bean.EventBean;
import util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

public class AdminEventDAO {

    // Display all events with organizer information
    public ArrayList<EventBean> getAllEvents()
            throws SQLException {

        ArrayList<EventBean> eventList =
                new ArrayList<EventBean>();

        String sql = "SELECT e.*, o.organizerName "
                + "FROM EVENT e "
                + "INNER JOIN ORGANIZER o "
                + "ON e.organizerID = o.organizerID "
                + "ORDER BY e.eventDate DESC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                EventBean event = new EventBean();

                event.setEventID(
                        rs.getString("eventID"));

                event.setOrganizerID(
                        rs.getString("organizerID"));

                event.setOrganizerName(
                        rs.getString("organizerName"));

                event.setEventTitle(
                        rs.getString("eventTitle"));

                event.setEventDesc(
                        rs.getString("eventDesc"));

                event.setEventCategory(
                        rs.getString("eventCategory"));

                event.setEventDate(
                        rs.getDate("eventDate"));

                event.setEventTime(
                        rs.getTime("eventTime"));

                event.setEventLocation(
                        rs.getString("eventLocation"));

                event.setEventStatus(
                        rs.getString("eventStatus"));

                event.setParticipantLimit(
                        rs.getInt("participantLimit"));

                event.setRegistrationDeadline(
                        rs.getDate("registrationDeadline"));

                eventList.add(event);
            }
        }

        return eventList;
    }

    // Count all events
    public int getTotalEvents() throws SQLException {

        String sql = "SELECT COUNT(*) FROM EVENT";

        return getCount(sql);
    }

    // Count published events
    public int getPublishedEvents() throws SQLException {

        String sql = "SELECT COUNT(*) FROM EVENT "
                + "WHERE UPPER(eventStatus) = 'PUBLISHED'";

        return getCount(sql);
    }

    // Count completed events
    public int getCompletedEvents() throws SQLException {

        String sql = "SELECT COUNT(*) FROM EVENT "
                + "WHERE UPPER(eventStatus) = 'COMPLETED'";

        return getCount(sql);
    }

    // Count cancelled events
    public int getCancelledEvents() throws SQLException {

        String sql = "SELECT COUNT(*) FROM EVENT "
                + "WHERE UPPER(eventStatus) = 'CANCELLED'";

        return getCount(sql);
    }

    // Reusable method to get event count
    private int getCount(String sql) throws SQLException {

        int total = 0;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            if (rs.next()) {
                total = rs.getInt(1);
            }
        }

        return total;
    }
}
