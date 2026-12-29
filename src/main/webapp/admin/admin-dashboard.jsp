
<%@page contentType="text/html" pageEncoding="UTF-8"
        session="false"
        import="java.util.List,bean.OrganizerBean,javax.servlet.http.HttpSession"%>

<%!
    // Display database information safely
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

    // Retrieve information from AdminDashboardServlet
    Integer totalOrganizers =
            (Integer) request.getAttribute("totalOrganizers");

    Integer publishedEvents =
            (Integer) request.getAttribute("publishedEvents");

    Integer organizersWithoutAccess =
            (Integer) request.getAttribute("organizersWithoutAccess");

    List<OrganizerBean> organizerList =
            (List<OrganizerBean>)
            request.getAttribute("organizerList");

    // Open through servlet to get database information
    if (organizerList == null) {

        response.sendRedirect(
                request.getContextPath()
                + "/AdminDashboardServlet");
        return;
    }
%>

<!DOCTYPE html>
<html>

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>SmartCampus - Admin Dashboard</title>

    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/css/style.css">
</head>

<body class="admin-page">

    <!-- HEADER -->

    <h1 class="brand-heading">

        <img src="<%= request.getContextPath() %>/images/logo.png"
             alt="SmartCampus Logo"
             class="brand-logo">

        SmartCampus
    </h1>


    <!-- NAVIGATION -->

    <a href="<%= request.getContextPath() %>/AdminDashboardServlet">
        Dashboard
    </a> |

    <a href="<%= request.getContextPath() %>/AdminServlet">
        Manage Users
    </a> |

    <a href="<%= request.getContextPath() %>/AdminEventServlet">
        Monitor Events
    </a> |

    <a href="<%= request.getContextPath() %>/LogoutServlet">
        Logout
    </a>

    <hr>


    <!-- SYSTEM OVERVIEW -->

    <h2>Manage System</h2>

    <h3>System Overview</h3>

    <table border="1" cellspacing="0" cellpadding="10">

        <tr>
            <th>Total Organizers</th>
            <th>Published Events</th>
            <th>Organizers Without Access</th>
        </tr>

        <tr>

            <td>
                <%= totalOrganizers == null
                        ? 0 : totalOrganizers %>
            </td>

            <td>
                <%= publishedEvents == null
                        ? 0 : publishedEvents %>
            </td>

            <td>
                <%= organizersWithoutAccess == null
                        ? 0 : organizersWithoutAccess %>
            </td>

        </tr>

    </table>


    <!-- SEARCH ORGANIZER -->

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


    <!-- ORGANIZER INFORMATION -->

    <br>

    <h3>Organizer Information</h3>

    <table border="1" cellspacing="0" cellpadding="8">

        <tr>
            <th>No.</th>
            <th>Name</th>
            <th>Role</th>
            <th>Email Address</th>
            <th>Access Status</th>
            <th>Action</th>
        </tr>

        <% if (organizerList.isEmpty()) { %>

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
                    Organizer
                </td>

                <td>
                    <%= escapeHtml(
                            organizer.getOrganizerEmail()) %>
                </td>

                <td>
                    <%= escapeHtml(
                            organizer.getAccessStatus()) %>
                </td>

                <td>
                    <input type="button"
                           value="View"
                           onclick="viewOrganizer(this)">
                </td>

            </tr>

        <%  }
           } %>

    </table>


    <!-- JAVASCRIPT -->

    <script>

        // Search organizer by name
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

        // Reset organizer search
        function resetSearch() {

            document.getElementById("searchName").value = "";

            var rows = document
                    .getElementsByClassName("organizer-row");

            for (var i = 0; i < rows.length; i++) {

                rows[i].style.display = "";
            }
        }

        // View organizer information
        function viewOrganizer(button) {

            var row = button.closest("tr");

            alert(
                "Organizer Name: " +
                row.cells[1].textContent.trim() +

                "\nRole: " +
                row.cells[2].textContent.trim() +

                "\nEmail: " +
                row.cells[3].textContent.trim() +

                "\nAccess Status: " +
                row.cells[4].textContent.trim()
            );
        }

    </script>

</body>
</html>
