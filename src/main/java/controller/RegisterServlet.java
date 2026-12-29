package controller;

import bean.StudentBean;
import dao.StudentDAO;
import util.PasswordUtil;

import java.io.IOException;
import java.security.GeneralSecurityException;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String fullName = request.getParameter("fullName");
        String studentId = request.getParameter("studentId");
        String email = request.getParameter("email");
        String faculty = request.getParameter("faculty");
        String course = request.getParameter("course");
        String phone = request.getParameter("studentNoPhone");
        String password = request.getParameter("password");
        String confirmPassword =
                request.getParameter("confirmPassword");

        if (fullName == null || studentId == null ||
                email == null || password == null ||
                confirmPassword == null ||
                fullName.trim().isEmpty() ||
                studentId.trim().isEmpty() ||
                email.trim().isEmpty()) {

            showError(request, response,
                    "Please complete all required fields.");
            return;
        }

        fullName = fullName.trim();
        studentId = studentId.trim();
        email = email.trim();

        if (fullName.length() > 150 ||
                studentId.length() > 30 ||
                email.length() > 150) {

            showError(request, response,
                    "One or more fields are too long.");
            return;
        }

        
        if (!email.matches(
                "(?i)^[A-Za-z0-9._%+-]+@student\\.uitm\\.edu\\.my$")) {

            showError(request, response,
                    "Registration is only allowed using a UiTM student email (@student.uitm.edu.my).");
            return;
        }


        if (faculty != null && faculty.length() > 100 ||
                course != null && course.length() > 100 ||
                phone != null && phone.length() > 20) {

            showError(request, response,
                    "Please check the length of your details.");
            return;
        }

        if (password.length() < 8) {
            showError(request, response,
                    "Password must contain at least 8 characters.");
            return;
        }

        if (!password.equals(confirmPassword)) {
            showError(request, response,
                    "Passwords do not match.");
            return;
        }

        try {
            StudentBean student = new StudentBean();

            student.setStudentID(studentId);
            student.setStudentName(fullName);
            student.setStudentEmail(email);
            student.setStudentFaculty(faculty);
            student.setStudentCourse(course);
            student.setStudentNoPhone(phone);

            String hashedPassword =
                    PasswordUtil.hashPassword(password);

            student.setStudentPassword(hashedPassword);

            StudentDAO studentDAO = new StudentDAO();

            boolean success =
                    studentDAO.registerStudent(student);

            if (success) {
                response.sendRedirect(
                        request.getContextPath()
                        + "/login.jsp?registered=1");
            } else {
                showError(request, response,
                        "Registration failed. Please try again.");
            }

        } catch (SQLException ex) {

            if ("23505".equals(ex.getSQLState())) {
                showError(request, response,
                        "Student ID or email is already registered.");
            } else {
                throw new ServletException(
                        "Database error during registration.", ex);
            }

        } catch (GeneralSecurityException ex) {
            throw new ServletException(
                    "Unable to secure the password.", ex);
        }
    }

    private void showError(HttpServletRequest request,
            HttpServletResponse response, String message)
            throws ServletException, IOException {

        request.setAttribute("error", message);

        request.getRequestDispatcher("/register.jsp")
                .forward(request, response);
    }
}
