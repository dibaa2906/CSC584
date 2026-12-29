
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">

        <title>SmartCampus - Login</title>

        <link rel="stylesheet"
              href="${pageContext.request.contextPath}/css/style.css">
    </head>

    <body class="login-page">

        <h1>
            <img src="${pageContext.request.contextPath}/images/logo.png"
                 alt="SmartCampus Logo"
                 class="auth-logo">
            SmartCampus
        </h1>

        <h2>Login</h2>
        <p>SIGN IN TO YOUR ACCOUNT</p>

        <%-- Display login error message --%>
        <%
            String error = (String) request.getAttribute("error");
            if (error != null) {
        %>
            <p style="color: red;">
                <%= error %>
            </p>
        <%
            }
        %>

        <%-- Display successful registration message --%>
        <%
            String registered = request.getParameter("registered");
            if ("1".equals(registered)) {
        %>
            <p style="color: green;">
                Registration successful! Please log in.
            </p>
        <%
            }
        %>

        <form action="${pageContext.request.contextPath}/LoginServlet"
              method="POST">

            <table border="0" cellspacing="4" cellpadding="5">

                <tr>
                    <td colspan="3">
                        <b>Select User Type:</b>
                    </td>
                </tr>

                <tr>
                    <td>
                        <label>
                            <input type="radio"
                                   name="role"
                                   value="student"
                                   checked>
                            Student
                        </label>
                    </td>

                    <td>
                        <label>
                            <input type="radio"
                                   name="role"
                                   value="organizer">
                            Event Organizer
                        </label>
                    </td>

                    <td>
                        <label>
                            <input type="radio"
                                   name="role"
                                   value="admin">
                            System Admin
                        </label>
                    </td>
                </tr>

                <tr>
                    <td>Email or Student ID:</td>
                    <td colspan="2">
                        <input type="text"
                               name="loginId"
                               placeholder="Enter email or student ID"
                               maxlength="150"
                               autocomplete="username"
                               required>
                    </td>
                </tr>

                <tr>
                    <td>Password:</td>
                    <td colspan="2">
                        <input type="password"
                               name="password"
                               placeholder="Enter password"
                               autocomplete="current-password"
                               required>
                    </td>
                </tr>

                <tr>
                    <td></td>
                    <td colspan="2">
                        <input type="submit" value="Login">
                    </td>
                </tr>

            </table>
        </form>

        
        <p>
            Don't have an account?
            <a href="${pageContext.request.contextPath}/register.jsp">
                Register here
            </a>

            <small style="display: block; margin-top: 10px; color: #666;">
                Student registration only.
                Event Organizer accounts are provided by the System Admin.
            </small>
        </p>


    </body>
</html>
