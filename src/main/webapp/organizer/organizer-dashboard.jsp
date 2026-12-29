<%@page contentType="text/html" pageEncoding="UTF-8" session="false"
        import="javax.servlet.http.HttpSession" %>
<%
    HttpSession orgSession = request.getSession(false);
    if (orgSession == null
            || !Boolean.TRUE.equals(orgSession.getAttribute("loggedIn"))
            || !"organizer".equals(orgSession.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String userName = (String) orgSession.getAttribute("userName");
    Integer totalEvents = (Integer) request.getAttribute("totalEvents");
    Integer ongoingEvents = (Integer) request.getAttribute("ongoingEvents");
    Integer completedEvents = (Integer) request.getAttribute("completedEvents");

    if (totalEvents == null) {
        response.sendRedirect(request.getContextPath() + "/EventServlet?action=dashboard");
        return;
    }
%>
<!doctype html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Organizer Dashboard - CampusConnect</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css" />
</head>
<body class="organizer-page organizer-dashboard-page">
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
        <h1>Organizer Dashboard</h1>
        <p>HELLO, <%= userName == null ? "EVENT ORGANIZER" : userName.toUpperCase() %></p>

        <section>
            <h2>Event Overview</h2>
            <table border="1" cellpadding="10">
                <tr>
                    <th>Total Events</th>
                    <th>Ongoing Events</th>
                    <th>Completed Events</th>
                </tr>
                <tr>
                    <td align="center"><%= totalEvents %></td>
                    <td align="center"><%= ongoingEvents %></td>
                    <td align="center"><%= completedEvents %></td>
                </tr>
            </table>
        </section>

        <br />

        <section>
            <h2>Quick Actions</h2>
            <ul>
                <li><a href="<%= request.getContextPath() %>/organizer/event-form.jsp">Create Event</a></li>
                <li><a href="<%= request.getContextPath() %>/EventServlet?action=list">Manage Events</a></li>
                <li><a href="<%= request.getContextPath() %>/organizer/attendance.jsp">View Participants</a></li>
            </ul>
        </section>
    </main>
</body>
</html>