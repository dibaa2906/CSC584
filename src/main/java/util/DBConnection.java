package util;

import java.sql.Connection;
import java.sql.SQLException;
import javax.naming.InitialContext;
import javax.naming.NamingException;
import javax.sql.DataSource;

public class DBConnection {

    public static Connection getConnection() throws SQLException {

        try {
            InitialContext context = new InitialContext();

            DataSource dataSource = (DataSource)
                    context.lookup("java:app/jdbc/smartcampus");

            return dataSource.getConnection();

        } catch (NamingException ex) {
            throw new SQLException(
                    "Database connection resource not found.", ex);
        }
    }
}
