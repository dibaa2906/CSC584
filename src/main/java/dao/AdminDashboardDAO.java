package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

import util.DBConnection;

public class AdminDashboardDAO {

    // Count all organizer accounts
    public int getTotalOrganizers() throws SQLException {

        String sql = "SELECT COUNT(*) FROM ORGANIZER";

        return getCount(sql);
    }

    // Count published events
    public int getPublishedEvents() throws SQLException {

        String sql = "SELECT COUNT(*) FROM EVENT "
                + "WHERE UPPER(eventStatus) = 'PUBLISHED'";

        return getCount(sql);
    }

    // Count organizers who have not been granted access
    public int getOrganizersWithoutAccess() throws SQLException {

        String sql = "SELECT COUNT(*) FROM ORGANIZER "
                + "WHERE accessStatus IS NULL "
                + "OR UPPER(accessStatus) <> 'GRANTED'";

        return getCount(sql);
    }

    // Reusable method to retrieve count from database
    private int getCount(String sql) throws SQLException {

        int total = 0;

        try (Connection connection =
                DBConnection.getConnection();

             PreparedStatement statement =
                connection.prepareStatement(sql);

             ResultSet result = statement.executeQuery()) {

            if (result.next()) {
                total = result.getInt(1);
            }
        }

        return total;
    }
}
