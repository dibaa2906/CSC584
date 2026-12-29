<%@page contentType="text/html" pageEncoding="UTF-8" session="false"
        import="java.util.ArrayList, bean.EventBean, javax.servlet.http.HttpSession" %>
<%!
    private String escapeHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>
<%
    HttpSession orgSession = request.getSession(false);
    if (orgSession == null
            || !Boolean.TRUE.equals(orgSession.getAttribute("loggedIn"))
            || !"organizer".equals(orgSession.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    ArrayList<EventBean> eventList =
            (ArrayList<EventBean>) request.getAttribute("eventList");
    if (eventList == null) {
        response.sendRedirect(request.getContextPath() + "/EventServlet?action=list");
        return;
    }

    String msg = request.getParameter("msg");
%>
<!doctype html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Manage Events - CampusConnect</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css" />
</head>
<body class="organizer-page organizer-manage-page">
    <header>
        <div class="brand">
            <img src="<%= request.getContextPath() %>/images/logo.png" alt="CampusConnect Logo" class="logo" />
            <h2>CampusConnect</h2>
        </div>
        <nav>
            <a href="<%= request.getContextPath() %>/EventServlet?action=dashboard">Dashboard</a> |
            <a href="<%= request.getContextPath() %>/EventServlet?action=list">Manage Events</a> |
            <a href="<%= request.getContextPath() %>/organizer/attendance.jsp">Participants</a> |
            <a href="<%= request.getContextPath() %>/LogoutServlet">Logout</a>
        </nav>
        <hr />
    </header>

    <main>
        <h1>Manage Event</h1>
        <p>CREATE, EDIT AND MONITOR YOUR EVENTS.</p>

        <% if ("created".equals(msg)) { %>
            <p style="color: green;"><strong>Event created successfully!</strong></p>
        <% } else if ("updated".equals(msg)) { %>
            <p style="color: green;"><strong>Event updated successfully!</strong></p>
        <% } else if ("cancelled".equals(msg)) { %>
            <p style="color: orange;"><strong>Event cancelled successfully.</strong></p>
        <% } %>

        <p>
            <a href="<%= request.getContextPath() %>/organizer/event-form.jsp" class="create-event-btn">
                + Create New Event
            </a>
        </p>

        <!-- Search and Filter -->
        <div class="event-filters">
            <input type="text" id="searchInput" placeholder="Search Events" oninput="filterEvents()" />

            <select id="categoryFilter" onchange="filterEvents()">
                <option value="ALL">All Categories</option>
                <option value="Seminar">Seminar</option>
                <option value="Workshop">Workshop</option>
                <option value="Sports">Sports</option>
                <option value="Cultural">Cultural</option>
            </select>

            <select id="statusFilter" onchange="filterEvents()">
                <option value="ALL">All Status</option>
                <option value="Published">Published</option>
                <option value="Completed">Completed</option>
                <option value="Cancelled">Cancelled</option>
            </select>

            <button type="button" onclick="filterEvents()">Search</button>
            <button type="button" onclick="resetFilters()">Reset</button>
        </div>

        <br />

        <table id="eventsTable" border="1" cellpadding="8" cellspacing="0">
            <thead>
                <tr>
                    <th>Event Title</th>
                    <th>Category</th>
                    <th>Date &amp; Deadline</th>
                    <th>Capacity</th>
                    <th>Status</th>
                    <th>Action</th>
                </tr>
            </thead>
            <tbody>
                <% if (eventList.isEmpty()) { %>
                    <tr>
                        <td colspan="6" align="center">No events found. Click "+ Create New Event" to add one.</td>
                    </tr>
                <% } else {
                    for (EventBean ev : eventList) {
                        String status = ev.getEventStatus() == null ? "Published" : ev.getEventStatus();
                        boolean isClosed = "Cancelled".equalsIgnoreCase(status) || "Completed".equalsIgnoreCase(status);
                %>
                    <tr>
                        <td><%= escapeHtml(ev.getEventTitle()) %></td>
                        <td><%= escapeHtml(ev.getEventCategory()) %></td>
                        <td><%= ev.getEventDate() %> (Deadline: <%= ev.getRegistrationDeadline() %>)</td>
                        <td align="center"><%= ev.getParticipantLimit() %></td>
                        <td><%= escapeHtml(status) %></td>
                        <td>
                            <a href="<%= request.getContextPath() %>/organizer/attendance.jsp?id=<%= escapeHtml(ev.getEventID()) %>">View Participants</a> |
                            <a href="<%= request.getContextPath() %>/EventServlet?action=edit&amp;id=<%= escapeHtml(ev.getEventID()) %>">Edit</a> |
                            <% if (isClosed) { %>
                                <button type="button" disabled><%= escapeHtml(status) %></button>
                            <% } else { %>
                                <form action="<%= request.getContextPath() %>/EventServlet" method="post" style="display:inline;"
                                      onsubmit="return confirm('Are you sure you want to cancel this event?');">
                                    <input type="hidden" name="action" value="cancel" />
                                    <input type="hidden" name="eventID" value="<%= escapeHtml(ev.getEventID()) %>" />
                                    <button type="submit">Cancel</button>
                                </form>
                            <% } %>
                        </td>
                    </tr>
                <%  }
                   } %>
            </tbody>
        </table>
    </main>

    <script>
        function filterEvents() {
            const searchText = document.getElementById("searchInput").value.toUpperCase().trim();
            const selectedCategory = document.getElementById("categoryFilter").value;
            const selectedStatus = document.getElementById("statusFilter").value;
            const rows = document.querySelectorAll("#eventsTable tbody tr");

            rows.forEach(function (row) {
                if (row.cells.length < 6) return;
                const title = row.cells[0].textContent.toUpperCase();
                const category = row.cells[1].textContent.trim();
                const status = row.cells[4].textContent.trim();

                const matchesSearch = title.includes(searchText);
                const matchesCategory = selectedCategory === "ALL" || category === selectedCategory;
                const matchesStatus = selectedStatus === "ALL" || status === selectedStatus;

                row.style.display = (matchesSearch && matchesCategory && matchesStatus) ? "" : "none";
            });
        }

        function resetFilters() {
            document.getElementById("searchInput").value = "";
            document.getElementById("categoryFilter").value = "ALL";
            document.getElementById("statusFilter").value = "ALL";
            filterEvents();
        }
    </script>
</body>
</html>