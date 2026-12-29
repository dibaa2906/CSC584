<%@page contentType="text/html" pageEncoding="UTF-8"
        session="false"
        import="java.util.List,bean.EventBean,javax.servlet.http.HttpSession"%>

<%!
    // Display database values safely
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

    // Format event date
    private String formatDate(java.sql.Date date) {

        if (date == null) {
            return "-";
        }

        return new java.text.SimpleDateFormat("dd/MM/yyyy")
                .format(date);
    }
%>

<%
    // Check System Admin login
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

    // Get information sent by AdminEventServlet
    List<EventBean> eventList =
            (List<EventBean>) request.getAttribute("eventList");

    if (eventList == null) {

        response.sendRedirect(
                request.getContextPath() + "/AdminEventServlet");
        return;
    }

    Integer totalEvents =
            (Integer) request.getAttribute("totalEvents");

    Integer publishedEvents =
            (Integer) request.getAttribute("publishedEvents");

    Integer completedEvents =
            (Integer) request.getAttribute("completedEvents");

    Integer cancelledEvents =
            (Integer) request.getAttribute("cancelledEvents");
%>

<!DOCTYPE html>
<html>

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>SmartCampus - Monitor Events</title>

    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/css/style.css">
</head>

<body class="monitor-events-page">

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
    </a> |

    <a href="<%= request.getContextPath() %>/LogoutServlet">
        Logout
    </a>

    <hr>

    <h2>Monitor Published Events</h2>


    <!-- ================================= -->
    <!-- EVENT OVERVIEW                    -->
    <!-- ================================= -->

    <h3>Event Overview</h3>

    <table border="1" cellspacing="0" cellpadding="10">

        <tr>
            <th>Total Events</th>
            <th>Published Events</th>
            <th>Completed Events</th>
            <th>Cancelled Events</th>
        </tr>

        <tr>

            <td>
                <%= totalEvents == null ? 0 : totalEvents %>
            </td>

            <td>
                <%= publishedEvents == null ? 0 : publishedEvents %>
            </td>

            <td>
                <%= completedEvents == null ? 0 : completedEvents %>
            </td>

            <td>
                <%= cancelledEvents == null ? 0 : cancelledEvents %>
            </td>

        </tr>

    </table>


    <!-- ================================= -->
    <!-- SEARCH EVENTS                     -->
    <!-- ================================= -->

    <br>

    <h3>Search Events</h3>

    <form onsubmit="return searchEvents(event);">

        <table border="0" cellspacing="4" cellpadding="5">

            <tr>

                <td>Event Name:</td>

                <td>
                    <input type="text"
                           id="searchEvent"
                           placeholder="Search event name">
                </td>

                <td>Event Status:</td>

                <td>
                    <select id="eventStatus">

                        <option value="">
                            All Status
                        </option>

                        <option value="Published">
                            Published
                        </option>

                        <option value="Completed">
                            Completed
                        </option>

                        <option value="Cancelled">
                            Cancelled
                        </option>

                    </select>
                </td>

                <td>

                    <input type="submit"
                           value="Search">

                    <input type="button"
                           value="Reset"
                           onclick="resetSearch()">

                </td>

            </tr>

        </table>

    </form>


    <!-- ================================= -->
    <!-- EVENT INFORMATION                 -->
    <!-- ================================= -->

    <br>

    <h3>Event List</h3>

    <table border="1" cellspacing="0" cellpadding="8">

        <tr>
            <th>No.</th>
            <th>Event Name</th>
            <th>Category</th>
            <th>Organizer</th>
            <th>Event Date</th>
            <th>Location</th>
            <th>Capacity</th>
            <th>Status</th>
            <th>Action</th>
        </tr>

        <% if (eventList.isEmpty()) { %>

            <tr>
                <td colspan="9"
                    style="text-align: center;">

                    No events found.

                </td>
            </tr>

        <% } else {

            int number = 1;

            for (EventBean eventBean : eventList) {
        %>

            <tr class="event-row">

                <td>
                    <%= number++ %>
                </td>

                <td>
                    <%= escapeHtml(
                            eventBean.getEventTitle()) %>
                </td>

                <td>
                    <%= escapeHtml(
                            eventBean.getEventCategory()) %>
                </td>

                <td>
                    <%= escapeHtml(
                            eventBean.getOrganizerName()) %>
                </td>

                <td>
                    <%= formatDate(
                            eventBean.getEventDate()) %>
                </td>

                <td>
                    <%= escapeHtml(
                            eventBean.getEventLocation()) %>
                </td>

                <td>
                    <%= eventBean.getParticipantLimit() %>
                </td>

                <td>
                    <%= escapeHtml(
                            eventBean.getEventStatus()) %>
                </td>

                <td>

                    <details>
                        <summary style="
                            background-color: #67349d;
                            color: white;
                            padding: 10px 15px;
                            border-radius: 6px;
                            cursor: pointer;
                            font-weight: bold;">

                            View

                        </summary>

                        <div style="
                            padding: 12px;
                            min-width: 220px;">

                            <p>
                                <strong>Event ID:</strong>
                                <%= escapeHtml(
                                        eventBean.getEventID()) %>
                            </p>

                            <p>
                                <strong>Description:</strong>
                                <%= escapeHtml(
                                        eventBean.getEventDesc()) %>
                            </p>

                            <p>
                                <strong>Time:</strong>
                                <%= eventBean.getEventTime() == null
                                        ? "-"
                                        : eventBean.getEventTime() %>
                            </p>

                            <p>
                                <strong>Registration Deadline:</strong>
                                <%= formatDate(
                                        eventBean.getRegistrationDeadline()) %>
                            </p>

                        </div>
                    </details>

                </td>

            </tr>

        <%  }
           } %>

    </table>


    <!-- ================================= -->
    <!-- SEARCH JAVASCRIPT                 -->
    <!-- ================================= -->

    <script>

        function searchEvents(event) {

            event.preventDefault();

            var searchName = document
                    .getElementById("searchEvent")
                    .value.toLowerCase();

            var selectedStatus = document
                    .getElementById("eventStatus")
                    .value.toLowerCase();

            var rows = document
                    .getElementsByClassName("event-row");

            for (var i = 0; i < rows.length; i++) {

                var eventName = rows[i].cells[1]
                        .textContent.toLowerCase();

                var eventStatus = rows[i].cells[7]
                        .textContent.trim().toLowerCase();

                if (eventName.includes(searchName)
                        && (selectedStatus === ""
                        || eventStatus === selectedStatus)) {

                    rows[i].style.display = "";

                } else {

                    rows[i].style.display = "none";
                }
            }

            return false;
        }

        function resetSearch() {

            document.getElementById("searchEvent").value = "";

            document.getElementById("eventStatus").value = "";

            var rows = document
                    .getElementsByClassName("event-row");

            for (var i = 0; i < rows.length; i++) {

                rows[i].style.display = "";
            }
        }

    </script>

</body>
</html>
