
package dao;

import bean.StudentBean;
import util.DBConnection;

import java.util.ArrayList;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class StudentDAO {

    // Register a new student
    // studentPassword must contain a password hash
    public boolean registerStudent(StudentBean student)
            throws SQLException {

        String sql = "INSERT INTO STUDENT "
                + "(studentID, studentName, studentEmail, "
                + "studentPassword, studentFaculty, "
                + "studentCourse, studentNoPhone) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, student.getStudentID());
            ps.setString(2, student.getStudentName());
            ps.setString(3, student.getStudentEmail());
            ps.setString(4, student.getStudentPassword());
            ps.setString(5, student.getStudentFaculty());
            ps.setString(6, student.getStudentCourse());
            ps.setString(7, student.getStudentNoPhone());

            return ps.executeUpdate() == 1;
        }
    }

    // Find a student using Student ID or email
    public StudentBean findStudentByLoginId(String loginId)
            throws SQLException {

        StudentBean student = null;

        String sql = "SELECT * FROM STUDENT "
                + "WHERE studentID = ? OR studentEmail = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, loginId);
            ps.setString(2, loginId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    student = new StudentBean();

                    student.setStudentID(
                            rs.getString("studentID"));

                    student.setStudentName(
                            rs.getString("studentName"));

                    student.setStudentEmail(
                            rs.getString("studentEmail"));

                    student.setStudentPassword(
                            rs.getString("studentPassword"));

                    student.setStudentFaculty(
                            rs.getString("studentFaculty"));

                    student.setStudentCourse(
                            rs.getString("studentCourse"));

                    student.setStudentNoPhone(
                            rs.getString("studentNoPhone"));
                }
            }
        }

        return student;
    }

    // Display all registered students for System Admin
    public ArrayList<StudentBean> getAllStudents()
            throws SQLException {

        ArrayList<StudentBean> studentList =
                new ArrayList<StudentBean>();

        String sql = "SELECT studentID, studentName, "
                + "studentEmail, studentFaculty, "
                + "studentCourse, studentNoPhone "
                + "FROM STUDENT ORDER BY studentName";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                StudentBean student = new StudentBean();

                student.setStudentID(
                        rs.getString("studentID"));

                student.setStudentName(
                        rs.getString("studentName"));

                student.setStudentEmail(
                        rs.getString("studentEmail"));

                student.setStudentFaculty(
                        rs.getString("studentFaculty"));

                student.setStudentCourse(
                        rs.getString("studentCourse"));

                student.setStudentNoPhone(
                        rs.getString("studentNoPhone"));

                studentList.add(student);
            }
        }

        return studentList;
    }
}
