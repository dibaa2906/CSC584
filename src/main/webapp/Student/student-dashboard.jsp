<%-- 
    Document   : student-dashboard
    Created on : Dec 31, 2026, 1:01:02 AM
    Author     : farraaleeya
--%>

<%@page contentType="text/html" pageEncoding="UTF-8" session="false"
        import="java.util.List,bean.EventBean,javax.servlet.http.HttpSession" %>

<%!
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
    // Check student session
    HttpSession studentSession = request.getSession(false);

    if (studentSession == null
            || !Boolean.TRUE.equals(studentSession.getAttribute("loggedIn"))
            || !"student".equals(studentSession.getAttribute("role"))) {

        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // Retrieve student information
    String userName = (String) studentSession.getAttribute("userName");

    // Retrieve dashboard information
    Integer registeredCount = (Integer) request.getAttribute("registeredCount");
    Integer favouriteCount = (Integer) request.getAttribute("favouriteCount");
    Integer completedCount = (Integer) request.getAttribute("completedCount");

    List<EventBean> upcomingEvents
            = (List<EventBean>) request.getAttribute("upcomingEvents");

    if (registeredCount == null
            || favouriteCount == null
            || completedCount == null
            || upcomingEvents == null) {

        response.sendRedirect(request.getContextPath()
                + "/StudentServlet?action=dashboard");
        return;
    }
%>

<!doctype html>
<html lang="en">

    <head>
        <meta charset="UTF-8" />
        <meta name="viewport"
              content="width=device-width, initial-scale=1.0" />

        <title>Student Dashboard | CampusConnect</title>

        <link rel="stylesheet"
              href="<%= request.getContextPath()%>/css/style.css" />
    </head>

    <body class="student-page">

        <!-- Navigation Bar -->
        <header>

            <nav>
                <table width="100%" cellpadding="10">
                    <tr>

                        <td width="45%">
                            <div class="brand">

                                <img src="<%= request.getContextPath()%>/images/logo.png"
                                     alt="CampusConnect Logo"
                                     class="logo" />

                                <strong>CampusConnect</strong>

                            </div>
                        </td>

                        <td align="center">
                            <a href="<%= request.getContextPath()%>/StudentServlet?action=events">
                                Explore Events
                            </a>
                        </td>

                        <td align="center">
                            <a href="<%= request.getContextPath()%>/StudentServlet?action=favourites">
                                My Interest
                            </a>
                        </td>

                        <td align="center">
                            <a href="<%= request.getContextPath()%>/StudentServlet?action=dashboard">
                                My Dashboard
                            </a>
                        </td>

                        <td align="right">
                            <a href="<%= request.getContextPath()%>/LogoutServlet">
                                Logout
                            </a>
                        </td>

                    </tr>
                </table>
            </nav>

        </header>

        <main>

            <!-- Dashboard Header -->
            <section class="dashboard-header">

                <h1>Student Dashboard</h1>

                <p>
                    Welcome back,
                    <%= userName == null ? "Student" : escapeHtml(userName)%>!
                </p>

            </section>

            <!-- Event Overview -->
            <section class="event-overview">

                <table width="100%">
                    <tr>

                        <td align="center">

                            <h2 id="registered-count">
                                <%= registeredCount%>
                            </h2>

                            <a href="<%= request.getContextPath()%>/StudentServlet?action=tickets">
                                Registered Events
                            </a>

                        </td>

                        <td align="center">

                            <h2 id="favourite-count">
                                <%= favouriteCount%>
                            </h2>

                            <a href="<%= request.getContextPath()%>/StudentServlet?action=favourites">
                                Favorites
                            </a>

                        </td>

                        <td align="center">

                            <h2 id="completed-count">
                                <%= completedCount%>
                            </h2>

                            <a href="<%= request.getContextPath()%>/StudentServlet?action=tickets#completed">
                                Completed Events
                            </a>

                        </td>

                    </tr>
                </table>

            </section>

            <!-- Upcoming Events -->
            <section class="upcoming-events">

                <h2>My Upcoming Events</h2>

                <a href="<%= request.getContextPath()%>/StudentServlet?action=tickets">
                    View All &gt;
                </a>

                <table border="1" width="100%"
                       cellpadding="10" cellspacing="0">

                    <thead>
                        <tr>
                            <th>Event</th>
                            <th>Date</th>
                            <th>Status</th>
                        </tr>
                    </thead>

                    <tbody id="upcoming-event-list">

                        <% if (upcomingEvents.isEmpty()) { %>

                        <tr>
                            <td colspan="3" align="center">
                                No upcoming events.
                            </td>
                        </tr>

                        <% } else {
                            for (EventBean event : upcomingEvents) {
                        %>

                        <tr>

                            <td>
                                <%= escapeHtml(event.getEventTitle())%>
                            </td>

                            <td>
                                <%= event.getEventDate()%>
                            </td>

                            <td>Registered</td>

                        </tr>

                        <%
                                }
                            }
                        %>

                    </tbody>

                </table>

            </section>

        </main>

    </body>

</html>