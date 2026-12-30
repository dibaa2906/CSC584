package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import util.DBConnection;

public class AttendanceDAO {

    public static class AttendanceRecord {
        private String registrationID;
        private String eventID;
        private String studentID;
        private String studentName;
        private String studentEmail;
        private String attendanceStatus;

        public AttendanceRecord(String registrationID, String eventID,
                String studentID, String studentName,
                String studentEmail, String attendanceStatus) {
            this.registrationID = registrationID;
            this.eventID = eventID;
            this.studentID = studentID;
            this.studentName = studentName;
            this.studentEmail = studentEmail;
            this.attendanceStatus = attendanceStatus;
        }

        public String getRegistrationID() { return registrationID; }
        public String getEventID() { return eventID; }
        public String getStudentID() { return studentID; }
        public String getStudentName() { return studentName; }
        public String getStudentEmail() { return studentEmail; }
        public String getAttendanceStatus() { return attendanceStatus; }
    }

    public List<AttendanceRecord> getAttendanceByEvent(String eventID) throws SQLException {
        List<AttendanceRecord> list = new ArrayList<>();
        String sql = "SELECT r.registrationID, r.eventID, s.studentID, s.studentName, "
                   + "s.studentEmail, r.attendanceStatus "
                   + "FROM EVENT_REGISTRATION r "
                   + "JOIN STUDENT s ON r.studentID = s.studentID "
                   + "WHERE r.eventID = ? "
                   + "ORDER BY s.studentName";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, eventID);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new AttendanceRecord(
                        rs.getString("registrationID"),
                        rs.getString("eventID"),
                        rs.getString("studentID"),
                        rs.getString("studentName"),
                        rs.getString("studentEmail"),
                        rs.getString("attendanceStatus")
                    ));
                }
            }
        }
        return list;
    }

    public boolean updateAttendanceStatus(String registrationID, String status) throws SQLException {
        String sql = "UPDATE EVENT_REGISTRATION SET attendanceStatus = ? WHERE registrationID = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setString(2, registrationID);
            return ps.executeUpdate() > 0;
        }
    }
}