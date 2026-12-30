/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package dao;

import bean.EventBean;
import util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

public class EventDiscoveryDAO {

    // Display all published events
    public ArrayList<EventBean> getPublishedEvents()
            throws SQLException {

        ArrayList<EventBean> eventList =
                new ArrayList<EventBean>();

        String sql = "SELECT e.*, o.organizerName "
                + "FROM EVENT e "
                + "INNER JOIN ORGANIZER o "
                + "ON e.organizerID = o.organizerID "
                + "WHERE UPPER(e.eventStatus) = 'PUBLISHED' "
                + "ORDER BY e.eventDate ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                eventList.add(mapEvent(rs));

            }
        }

        return eventList;
    }

    // Retrieve a single event by event ID
    public EventBean getEventById(String eventID)
            throws SQLException {

        String sql = "SELECT e.*, o.organizerName "
                + "FROM EVENT e "
                + "INNER JOIN ORGANIZER o "
                + "ON e.organizerID = o.organizerID "
                + "WHERE e.eventID = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, eventID);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    return mapEvent(rs);

                }
            }
        }

        return null;
    }

    // Map event information from database to EventBean
    static EventBean mapEvent(ResultSet rs)
            throws SQLException {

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

        event.setRegistrationDeadline(
                rs.getDate("registrationDeadline"));

        return event;
    }
}
