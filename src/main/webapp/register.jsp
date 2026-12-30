<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <title>SmartCampus - Create Account</title>

        <meta charset="UTF-8">
        <meta name="viewport"
              content="width=device-width, initial-scale=1.0">

        <link rel="stylesheet"
              href="${pageContext.request.contextPath}/css/style.css">
    </head>

    <body class="register-page">

        <h1>
            <img src="${pageContext.request.contextPath}/images/logo.png"
                 alt="SmartCampus Logo"
                 class="auth-logo">
            SmartCampus
        </h1>

        <h2>Create Account</h2>

        <p>REGISTER AS A STUDENT TO DISCOVER CAMPUS EVENTS</p>

        <form action="${pageContext.request.contextPath}/RegisterServlet"
              method="POST"
              onsubmit="return validateRegistration();">

            <div class="register-error" role="alert">
                ${requestScope.error}
            </div>

            <table border="0" cellspacing="4" cellpadding="5">

                <tr>
                    <td>Full Name:</td>
                    <td>
                        <input type="text"
                               name="fullName"
                               placeholder="Enter your full name"
                               maxlength="150"
                               required>
                    </td>
                </tr>

                <tr>
                    <td>Student ID:</td>
                    <td>
                        <input type="text"
                               name="studentId"
                               placeholder="eg: 2026123456"
                               maxlength="30"
                               required>
                    </td>
                </tr>

                
                <tr>
                    <td>Email Address:</td>
                    <td>
                        <input type="email"
                               name="email"
                               placeholder="eg: 2026123456@student.uitm.edu.my"
                               pattern=".+@student\.uitm\.edu\.my"
                               title="Please use your UiTM student email ending with @student.uitm.edu.my"
                               maxlength="150"
                               required>
                    </td>
                </tr>


                <tr>
                    <td>Faculty:</td>
                    <td>
                        <input type="text"
                               name="faculty"
                               placeholder="eg: FSKM"
                               maxlength="100"
                               required>
                    </td>
                </tr>

                <tr>
                    <td>Course Code:</td>
                    <td>
                        <input type="text"
                               name="course"
                               placeholder="Course code only. eg: CS230"
                               pattern="[A-Za-z]{2,5}[0-9]{2,4}[A-Za-z]?"
                               title="Enter course code only, eg: CS230"
                               maxlength="15"
                               required>
                    </td>
                </tr>

                
                <tr>
                    <td>Phone Number:</td>
                    <td>
                        <input type="tel"
                               name="studentNoPhone"
                               placeholder="0123456789"
                               pattern="0[0-9]{9,10}"
                               title="Enter a valid 10 or 11 digit phone number"
                               maxlength="11"
                               style="width: 100%;
                                      height: 44px;
                                      padding: 12px;
                                      border: 1px solid #cfc4d9;
                                      border-radius: 6px;
                                      box-sizing: border-box;
                                      font-size: 14px;"
                               required>
                    </td>
                </tr>


                <tr>
                    <td>Password:</td>
                    <td>
                        <input type="password"
                               id="password"
                               name="password"
                               placeholder="At least 8 characters"
                               minlength="8"
                               required>
                    </td>
                </tr>

                <tr>
                    <td>Confirm Password:</td>
                    <td>
                        <input type="password"
                               id="confirmPassword"
                               name="confirmPassword"
                               placeholder="Re-enter your password"
                               minlength="8"
                               required>
                    </td>
                </tr>

                <tr>
                    <td></td>
                    <td>
                        <input type="submit" value="Register">
                        <input type="reset" value="Clear">
                    </td>
                </tr>

            </table>

        </form>

        <p>
            Already have an account?
            <a href="${pageContext.request.contextPath}/login.jsp">
                Login here
            </a>
        </p>

        <script>
            function validateRegistration() {

                var password =
                    document.getElementById("password").value;

                var confirmPassword =
                    document.getElementById("confirmPassword").value;

                if (password !== confirmPassword) {
                    alert("Passwords do not match. Please try again.");
                    return false;
                }

                return true;
            }
        </script>

    </body>
</html>
