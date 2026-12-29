
<%@page contentType="text/html" pageEncoding="UTF-8"
        session="false"
        import="java.util.List,bean.OrganizerBean,bean.StudentBean,javax.servlet.http.HttpSession"%>

<%!
    // Display database values safely in HTML
    private String escapeHtml(String value) {

        if (value == null) {
            return "";
        }

        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    // Check System Admin session
    HttpSession adminSession = request.getSession(false);

    if (adminSession == null
            || !Boolean.TRUE.equals(
                    adminSession.getAttribute("loggedIn"))
            || !"admin".equals(
                    adminSession.getAttribute("role"))) {

        response.sendRedirect(
                request.getContextPath() + "/login.jsp");
        return;
    }

    // Retrieve organizer list
    List<OrganizerBean> organizerList =
            (List<OrganizerBean>)
            request.getAttribute("organizerList");

    // Retrieve student list
    List<StudentBean> studentList =
            (List<StudentBean>)
            request.getAttribute("studentList");

    String error =
            (String) request.getAttribute("error");

    String success =
            request.getParameter("success");
%>

<!DOCTYPE html>
<html>

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>SmartCampus - Manage Users</title>

    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/css/style.css">
</head>

<body>

    <h1 class="brand-heading">

        <img src="<%= request.getContextPath() %>/images/logo.png"
             alt="SmartCampus Logo"
             class="brand-logo">

        SmartCampus
    </h1>

    <!-- Navigation -->

    
    <a href="<%= request.getContextPath() %>/AdminDashboardServlet">
        Dashboard
    </a>
     |

    <a href="<%= request.getContextPath() %>/AdminServlet">
        Manage Users
    </a> |


    <a href="<%= request.getContextPath() %>/AdminEventServlet">
        Monitor Events
    </a>
     |

    <a href="<%= request.getContextPath() %>/LogoutServlet">
        Logout
    </a>

    <hr>

    <h2>Manage Users</h2>

    <!-- Success Messages -->

    <% if ("added".equals(success)) { %>

        <p style="color: green;">
            Organizer account created successfully.
            Access must be granted before login.
        </p>

    <% } else if ("grant".equals(success)) { %>

        <p style="color: green;">
            Organizer access granted successfully.
        </p>

    <% } else if ("revoke".equals(success)) { %>

        <p style="color: green;">
            Organizer access revoked successfully.
        </p>

    <% } %>

    <!-- Error Message -->

    <% if (error != null && !error.isEmpty()) { %>

        <p style="color: red;">
            <%= escapeHtml(error) %>
        </p>

    <% } %>


    <!-- ================================= -->
    <!-- ADD NEW ORGANIZER ACCOUNT         -->
    <!-- ================================= -->

    <h3>Add New Organizer Account</h3>

    <form action="<%= request.getContextPath() %>/AdminServlet"
          method="POST">

        <input type="hidden"
               name="action"
               value="add">

        <table border="0" cellspacing="4" cellpadding="5">

            <tr>
                <td>Organizer Name:</td>

                <td>
                    <input type="text"
                           name="organizerName"
                           placeholder="Computer Science Club"
                           maxlength="150"
                           required>
                </td>
            </tr>

            <tr>
                <td>Organizer Type:</td>

                <td>
                    <select name="organizerType" required>

                        <option value="">
                            Select Type
                        </option>

                        <option value="Club">
                            Club
                        </option>

                        <option value="Society">
                            Society
                        </option>

                        <option value="Department">
                            Department
                        </option>

                        <option value="Student Council">
                            Student Council
                        </option>

                    </select>
                </td>
            </tr>

            <tr>
                <td>Organizer Email:</td>

                <td>
                    <input type="email"
                           name="organizerEmail"
                           placeholder="csclub@uitm.edu.my"
                           maxlength="150"
                           required>
                </td>
            </tr>

            <tr>
                <td>Initial Password:</td>

                <td>
                    <input type="password"
                           name="organizerPassword"
                           placeholder="At least 8 characters"
                           minlength="8"
                           required>
                </td>
            </tr>

            <tr>
                <td></td>

                <td>
                    <input type="submit"
                           value="Add Organizer">

                    <input type="reset"
                           value="Clear">
                </td>
            </tr>

        </table>

    </form>


    <!-- ================================= -->
    <!-- SEARCH ORGANIZER                  -->
    <!-- ================================= -->

    <br>

    <h3>Search Organizer</h3>

    <form onsubmit="return false;">

        <table border="0" cellspacing="4" cellpadding="5">

            <tr>
                <td>Organizer Name:</td>

                <td>
                    <input type="text"
                           id="searchName"
                           placeholder="Search organizer name">
                </td>

                <td>
                    <input type="button"
                           value="Search"
                           onclick="searchOrganizer()">

                    <input type="button"
                           value="Reset"
                           onclick="resetSearch()">
                </td>
            </tr>

        </table>

    </form>


    <!-- ================================= -->
    <!-- ORGANIZER INFORMATION             -->
    <!-- ================================= -->

    <br>

    <h3>Organizer Information</h3>

    <table border="1" cellspacing="0" cellpadding="8">

        <tr>
            <th>No.</th>
            <th>Name</th>
            <th>Email Address</th>
            <th>Organizer Type</th>
            <th>Access Status</th>
            <th>Action</th>
        </tr>

        <% if (organizerList == null
                || organizerList.isEmpty()) { %>

            <tr>
                <td colspan="6"
                    style="text-align: center;">

                    No organizer accounts found.

                </td>
            </tr>

        <% } else {

            int number = 1;

            for (OrganizerBean organizer : organizerList) {
        %>

            <tr class="organizer-row">

                <td>
                    <%= number++ %>
                </td>

                <td>
                    <%= escapeHtml(
                            organizer.getOrganizerName()) %>
                </td>

                <td>
                    <%= escapeHtml(
                            organizer.getOrganizerEmail()) %>
                </td>

                <td>
                    <%= escapeHtml(
                            organizer.getOrganizerType()) %>
                </td>

                <td>
                    <%= escapeHtml(
                            organizer.getAccessStatus()) %>
                </td>

                <td>

                    <% if (!"Granted".equalsIgnoreCase(
                            organizer.getAccessStatus())) { %>

                        <!-- Grant Access -->

                        <form action="<%= request.getContextPath() %>/AdminServlet"
                              method="POST">

                            <input type="hidden"
                                   name="action"
                                   value="grant">

                            <input type="hidden"
                                   name="organizerID"
                                   value="<%= escapeHtml(
                                           organizer.getOrganizerID()) %>">

                            <input type="submit"
                                   value="Grant Access">

                        </form>

                    <% } else { %>

                        <!-- Revoke Access -->

                        <form action="<%= request.getContextPath() %>/AdminServlet"
                              method="POST"
                              onsubmit="return confirm(
                              'Are you sure you want to revoke access?');">

                            <input type="hidden"
                                   name="action"
                                   value="revoke">

                            <input type="hidden"
                                   name="organizerID"
                                   value="<%= escapeHtml(
                                           organizer.getOrganizerID()) %>">

                            <input type="submit"
                                   value="Revoke Access">

                        </form>

                    <% } %>

                </td>

            </tr>

        <%  }
           } %>

    </table>


    <!-- ================================= -->
    <!-- REGISTERED STUDENT ACCOUNTS       -->
    <!-- ================================= -->

    <br>

    <h3>Registered Student Accounts</h3>

    <table border="1" cellspacing="0" cellpadding="8">

        <tr>
            <th>No.</th>
            <th>Student ID</th>
            <th>Full Name</th>
            <th>Email Address</th>
            <th>Faculty</th>
            <th>Course Code</th>
            <th>Phone Number</th>
        </tr>

        <% if (studentList == null
                || studentList.isEmpty()) { %>

            <tr>
                <td colspan="7"
                    style="text-align: center;">

                    No registered students found.

                </td>
            </tr>

        <% } else {

            int studentNumber = 1;

            for (StudentBean student : studentList) {
        %>

            <tr>

                <td>
                    <%= studentNumber++ %>
                </td>

                <td>
                    <%= escapeHtml(
                            student.getStudentID()) %>
                </td>

                <td>
                    <%= escapeHtml(
                            student.getStudentName()) %>
                </td>

                <td>
                    <%= escapeHtml(
                            student.getStudentEmail()) %>
                </td>

                <td>
                    <%= escapeHtml(
                            student.getStudentFaculty()) %>
                </td>

                <td>
                    <%= escapeHtml(
                            student.getStudentCourse()) %>
                </td>

                <td>
                    <%= escapeHtml(
                            student.getStudentNoPhone()) %>
                </td>

            </tr>

        <%  }
           } %>

    </table>


    <!-- ================================= -->
    <!-- SEARCH ORGANIZER JAVASCRIPT       -->
    <!-- ================================= -->

    <script>

        function searchOrganizer() {

            var searchName = document
                    .getElementById("searchName")
                    .value.toLowerCase();

            var rows = document
                    .getElementsByClassName("organizer-row");

            for (var i = 0; i < rows.length; i++) {

                var name = rows[i].cells[1]
                        .textContent.toLowerCase();

                if (name.includes(searchName)) {

                    rows[i].style.display = "";

                } else {

                    rows[i].style.display = "none";
                }
            }
        }

        function resetSearch() {

            document.getElementById("searchName").value = "";

            var rows = document
                    .getElementsByClassName("organizer-row");

            for (var i = 0; i < rows.length; i++) {

                rows[i].style.display = "";
            }
        }

    </script>

</body>
</html>
