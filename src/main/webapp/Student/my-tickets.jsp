<%-- 
    Document   : my-tickets
    Created on : Dec 31, 2026, 1:14:54 AM
    Author     : farraaleeya
--%>

<%@page contentType="text/html" pageEncoding="UTF-8" session="false"
        import="java.util.List,java.util.Map,java.sql.Date,java.time.LocalDate,java.text.SimpleDateFormat,java.util.Locale,java.net.URLEncoder,bean.EventBean,javax.servlet.http.HttpSession" %>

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

    // Retrieve registered events
    List<EventBean> registeredEvents
            = (List<EventBean>) request.getAttribute("registeredEvents");

    Map<String, String> registrationStatuses
            = (Map<String, String>) request.getAttribute("registrationStatuses");

    if (registeredEvents == null || registrationStatuses == null) {

        response.sendRedirect(request.getContextPath()
                + "/StudentServlet?action=tickets");
        return;
    }

    Date today = Date.valueOf(LocalDate.now());

    SimpleDateFormat dateFormat
            = new SimpleDateFormat("d MMMM yyyy", Locale.ENGLISH);
%>

<!doctype html>
<html lang="en">

    <head>

        <meta charset="UTF-8" />

        <meta name="viewport"
              content="width=device-width, initial-scale=1.0" />

        <title>Registered Event History | CampusConnect</title>

        <link rel="stylesheet"
              href="<%= request.getContextPath()%>/css/style.css" />

    </head>

    <body class="student-page student-tickets-page">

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
                                Log Out
                            </a>

                        </td>

                    </tr>

                </table>

            </nav>

        </header>

        <main>

            <!-- Back Button -->
            <p>

                <a href="<%= request.getContextPath()%>/StudentServlet?action=dashboard">

                    &larr; Back to Student Dashboard

                </a>

            </p>

            <!-- Page Header -->
            <section class="page-header">

                <h1>📅 Registered Event History</h1>

                <p>A record of all events you have registered for.</p>

            </section>

            <br />

            <!-- Event Filter Tabs -->
            <section class="event-filter">

                <table border="1" width="100%"
                       cellpadding="15" cellspacing="0">

                    <tr>

                        <td width="33%" align="center">

                            <a href="#all" id="all-tab">
                                All Events (0)
                            </a>

                        </td>

                        <td width="33%" align="center">

                            <a href="#upcoming" id="upcoming-tab">
                                Upcoming (0)
                            </a>

                        </td>

                        <td width="33%" align="center">

                            <a href="#completed" id="completed-tab">
                                Completed (0)
                            </a>

                        </td>

                    </tr>

                </table>

            </section>

            <br /><br />

            <!-- Registered Event Table -->
            <section class="registered-events">

                <table border="1" width="100%"
                       cellpadding="15" cellspacing="0">

                    <thead>

                        <tr>

                            <th width="35%">Event</th>

                            <th width="30%">Date</th>

                            <th width="20%">Status</th>

                            <th width="15%">Action</th>

                        </tr>

                    </thead>

                    <tbody id="event-history">

                        <%
                            for (EventBean event : registeredEvents) {

                                String registrationStatus
                                        = registrationStatuses.get(event.getEventID());

                                boolean isRegistered
                                        = "Registered".equalsIgnoreCase(registrationStatus);

                                boolean isWaitlisted
                                        = "Waitlisted".equalsIgnoreCase(registrationStatus);

                                boolean isCancelled
                                        = "Cancelled".equalsIgnoreCase(event.getEventStatus());

                                boolean isPast = event.getEventDate() != null
                                        && event.getEventDate().before(today);

                                String status = registrationStatus == null
                                        ? "Unknown" : registrationStatus;

                                String group = "other";

                                if (isCancelled) {

                                    status = "Cancelled";

                                } else if (isRegistered && (isPast
                                        || "Completed".equalsIgnoreCase(event.getEventStatus()))) {

                                    status = "Completed";
                                    group = "completed";

                                } else if ((isRegistered || isWaitlisted)
                                        && event.getEventDate() != null
                                        && !isPast
                                        && "Published".equalsIgnoreCase(event.getEventStatus())) {

                                    group = "upcoming";
                                }

                                String eventDate = event.getEventDate() == null
                                        ? "-"
                                        : dateFormat.format(event.getEventDate());
                        %>

                        <tr class="event-row"
                            data-group="<%= group%>">

                            <td>

                                <%= escapeHtml(event.getEventTitle())%>

                            </td>

                            <td>

                                📅 <%= eventDate%>

                            </td>

                            <td align="center">

                                <%= escapeHtml(status)%>

                            </td>

                            <td align="center">

                                <a href="<%= request.getContextPath()%>/StudentServlet?action=details&amp;id=<%= URLEncoder.encode(event.getEventID(), "UTF-8")%>">

                                    View

                                </a>

                            </td>

                        </tr>

                        <% }%>

                        <!-- Empty Message -->
                        <tr id="no-events" style="display: none;">

                            <td colspan="4" align="center">

                                No events found.

                            </td>

                        </tr>

                    </tbody>

                </table>

            </section>

        </main>

        <script>

            const eventRows =
                    document.querySelectorAll(".event-row");

            // Display selected event history
            function displayEvents(filter) {

                let total = 0;
                let upcoming = 0;
                let completed = 0;
                let visibleCount = 0;

                eventRows.forEach(function (row) {

                    total++;

                    const group = row.dataset.group;

                    if (group === "upcoming") {
                        upcoming++;

                    } else if (group === "completed") {
                        completed++;
                    }

                    if (filter === "all" || group === filter) {

                        row.style.display = "";
                        visibleCount++;

                    } else {

                        row.style.display = "none";

                    }

                });

                // Update event counts
                document.getElementById("all-tab").textContent =
                        "All Events (" + total + ")";

                document.getElementById("upcoming-tab").textContent =
                        "Upcoming (" + upcoming + ")";

                document.getElementById("completed-tab").textContent =
                        "Completed (" + completed + ")";

                // Highlight selected tab
                document.getElementById("all-tab").style.fontWeight =
                        filter === "all" ? "bold" : "normal";

                document.getElementById("upcoming-tab").style.fontWeight =
                        filter === "upcoming" ? "bold" : "normal";

                document.getElementById("completed-tab").style.fontWeight =
                        filter === "completed" ? "bold" : "normal";

                // Display empty message
                document.getElementById("no-events").style.display =
                        visibleCount === 0 ? "" : "none";
            }

            // Handle selected tab
            function loadSelectedTab() {

                const filter = window.location.hash.substring(1);

                if (filter === "upcoming") {

                    displayEvents("upcoming");

                } else if (filter === "completed") {

                    displayEvents("completed");

                } else {

                    displayEvents("all");

                }
            }

            loadSelectedTab();

            window.addEventListener("hashchange", loadSelectedTab);

            window.addEventListener("pageshow", loadSelectedTab);

        </script>

    </body>

</html>
