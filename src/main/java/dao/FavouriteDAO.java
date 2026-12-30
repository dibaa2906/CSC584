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
import java.util.UUID;

public class FavouriteDAO {

    // Count total favourite events
    public int getFavouriteCount(String studentID)
            throws SQLException {

        String sql = "SELECT COUNT(*) FROM INTERESTED_EVENT "
                + "WHERE studentID = ?";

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

    // Check if event is already saved
    public boolean isFavourite(String studentID,
            String eventID) throws SQLException {

        String sql = "SELECT interestedID "
                + "FROM INTERESTED_EVENT "
                + "WHERE studentID = ? AND eventID = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, studentID);
            ps.setString(2, eventID);

            try (ResultSet rs = ps.executeQuery()) {

                return rs.next();

            }
        }
    }

    // Retrieve all favourite events
    public ArrayList<EventBean> getFavouriteEvents(String studentID)
            throws SQLException {

        ArrayList<EventBean> eventList =
                new ArrayList<EventBean>();

        String sql = "SELECT e.*, o.organizerName "
                + "FROM INTERESTED_EVENT i "
                + "INNER JOIN EVENT e "
                + "ON i.eventID = e.eventID "
                + "INNER JOIN ORGANIZER o "
                + "ON e.organizerID = o.organizerID "
                + "WHERE i.studentID = ? "
                + "ORDER BY i.savedDate DESC";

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

    // Add event to My Interest
    public boolean addFavourite(String studentID,
            String eventID) throws SQLException {

        // Prevent duplicate favourite
        if (isFavourite(studentID, eventID)) {

            return true;

        }

        // Check event availability
        EventDiscoveryDAO eventDAO = new EventDiscoveryDAO();

        EventBean event = eventDAO.getEventById(eventID);

        if (event == null
                || !"Published".equalsIgnoreCase(
                        event.getEventStatus())) {

            return false;

        }

        // Generate interested ID
        String interestedID = "IN"
                + UUID.randomUUID().toString()
                        .replace("-", "")
                        .substring(0, 28);

        String sql = "INSERT INTO INTERESTED_EVENT "
                + "(interestedID, studentID, eventID, savedDate) "
                + "VALUES (?, ?, ?, CURRENT_TIMESTAMP)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, interestedID);
            ps.setString(2, studentID);
            ps.setString(3, eventID);

            return ps.executeUpdate() == 1;

        } catch (SQLException ex) {

            // Handle duplicate favourite records
            if ("23505".equals(ex.getSQLState())
                    && isFavourite(studentID, eventID)) {

                return true;

            }

            throw ex;
        }
    }

    // Remove event from My Interest
    public boolean removeFavourite(String studentID,
            String eventID) throws SQLException {

        String sql = "DELETE FROM INTERESTED_EVENT "
                + "WHERE studentID = ? AND eventID = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, studentID);
            ps.setString(2, eventID);

            return ps.executeUpdate() > 0;
        }
    }
}
