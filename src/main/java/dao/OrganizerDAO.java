package dao;

import bean.OrganizerBean;
import util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;

public class OrganizerDAO {

    // Add a new organizer account
    public boolean addOrganizer(OrganizerBean organizer)
            throws SQLException {

        String sql = "INSERT INTO ORGANIZER "
                + "(organizerID, organizerName, organizerType, "
                + "organizerEmail, organizerPassword, accessStatus) "
                + "VALUES (?, ?, ?, ?, ?, ?)";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement =
                     connection.prepareStatement(sql)) {

            statement.setString(1, organizer.getOrganizerID());
            statement.setString(2, organizer.getOrganizerName());
            statement.setString(3, organizer.getOrganizerType());
            statement.setString(4, organizer.getOrganizerEmail());
            statement.setString(5, organizer.getOrganizerPassword());
            statement.setString(6, "Revoked");

            int result = statement.executeUpdate();

            return result > 0;
        }
    }

    // Display all organizer accounts
    public ArrayList<OrganizerBean> getAllOrganizers()
            throws SQLException {

        ArrayList<OrganizerBean> organizerList =
                new ArrayList<OrganizerBean>();

        String sql = "SELECT organizerID, organizerName, "
                + "organizerType, organizerEmail, accessStatus "
                + "FROM ORGANIZER ORDER BY organizerID";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement =
                     connection.prepareStatement(sql);
             ResultSet result = statement.executeQuery()) {

            while (result.next()) {

                OrganizerBean organizer = new OrganizerBean();

                organizer.setOrganizerID(
                        result.getString("organizerID"));

                organizer.setOrganizerName(
                        result.getString("organizerName"));

                organizer.setOrganizerType(
                        result.getString("organizerType"));

                organizer.setOrganizerEmail(
                        result.getString("organizerEmail"));

                organizer.setAccessStatus(
                        result.getString("accessStatus"));

                organizerList.add(organizer);
            }
        }

        return organizerList;
    }

    // Grant or revoke organizer access
    public boolean updateAccessStatus(String organizerID,
                                      String accessStatus)
            throws SQLException {

        if (!"Granted".equals(accessStatus)
                && !"Revoked".equals(accessStatus)) {
            return false;
        }

        String sql = "UPDATE ORGANIZER "
                + "SET accessStatus = ? "
                + "WHERE organizerID = ?";

        try (Connection connection = DBConnection.getConnection();
             PreparedStatement statement =
                     connection.prepareStatement(sql)) {

            statement.setString(1, accessStatus);
            statement.setString(2, organizerID);

            int result = statement.executeUpdate();

            return result > 0;
        }
    }
}
