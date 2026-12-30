<%-- 
    Document   : events
    Created on : Dec 31, 2026, 1:11:39 AM
    Author     : farraaleeya
--%>

<%@page contentType="text/html" pageEncoding="UTF-8" session="false"
        import="java.util.List,java.text.SimpleDateFormat,java.util.Locale,java.net.URLEncoder,bean.EventBean,javax.servlet.http.HttpSession" %>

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

    private String getEventImage(String category) {

        if ("Seminar".equalsIgnoreCase(category)) {
            return "leadership.jpg";

        } else if ("Workshop".equalsIgnoreCase(category)) {
            return "ai-workshop.jpg";

        } else if ("Talk".equalsIgnoreCase(category)) {
            return "career-talk.jpg";

        } else if ("Sports".equalsIgnoreCase(category)) {
            return "fun-run.jpg";

        } else if ("Volunteer".equalsIgnoreCase(category)) {
            return "volunteer.jpg";

        } else if ("Competition".equalsIgnoreCase(category)) {
            return "coding.jpg";
        }

        return "logo.png";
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

    // Retrieve published events
    List<EventBean> eventList
            = (List<EventBean>) request.getAttribute("eventList");

    if (eventList == null) {
        response.sendRedirect(request.getContextPath()
                + "/StudentServlet?action=events");
        return;
    }

    SimpleDateFormat dateFormat
            = new SimpleDateFormat("d MMMM yyyy", Locale.ENGLISH);
%>

<!doctype html>
<html lang="en">

    <head>

        <meta charset="UTF-8" />

        <meta name="viewport"
              content="width=device-width, initial-scale=1.0" />

        <title>Discover Events | CampusConnect</title>

        <link rel="stylesheet"
              href="<%= request.getContextPath()%>/css/style.css" />

    </head>

    <body class="student-page student-events-page">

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

            <!-- Page Header -->
            <section class="page-header">

                <h1>Discover Campus Events</h1>

                <p>Explore and register for campus events</p>

            </section>

            <!-- Search and Filter -->
            <section class="search-filter">

                <table width="100%" cellpadding="10">

                    <tr>

                        <td>

                            <input type="search"
                                   id="search-event"
                                   placeholder="Search Events"
                                   size="50"
                                   oninput="filterEvents()" />

                        </td>

                        <td>

                            <button type="button"
                                    onclick="filterEvents()">
                                Search
                            </button>

                        </td>

                        <td>

                            <select id="category"
                                    onchange="filterEvents()">

                                <option value="">All Categories</option>
                                <option value="seminar">Seminar</option>
                                <option value="workshop">Workshop</option>
                                <option value="talk">Talk</option>
                                <option value="sports">Sports</option>
                                <option value="volunteer">Volunteer</option>
                                <option value="competition">Competition</option>
                                <option value="cultural">Cultural</option>

                            </select>

                        </td>

                        <td>

                            <input type="date"
                                   id="event-date"
                                   onchange="filterEvents()" />

                        </td>

                        <td>

                            <button type="button"
                                    onclick="resetFilter()">
                                Reset
                            </button>

                        </td>

                    </tr>

                </table>

            </section>

            <!-- Event Listing -->
            <section id="event-list">

                <table width="100%"
                       cellpadding="15"
                       cellspacing="15">

                    <tbody id="event-container">

                        <%
                            int index = 0;

                            for (EventBean event : eventList) {

                                String eventDate
                                        = event.getEventDate() == null
                                        ? ""
                                        : event.getEventDate().toString();

                                String formattedDate
                                        = event.getEventDate() == null
                                        ? "-"
                                        : dateFormat.format(event.getEventDate());

                                if (index % 2 == 0) {
                        %>

                        <tr>

                            <% }%>

                            <td width="50%"
                                valign="top"
                                class="event-cell"
                                data-name="<%= escapeHtml(event.getEventTitle())%>"
                                data-location="<%= escapeHtml(event.getEventLocation())%>"
                                data-category="<%= escapeHtml(event.getEventCategory())%>"
                                data-date="<%= eventDate%>">

                                <article class="event-card">

                                    <table border="1"
                                           width="100%"
                                           cellpadding="15">

                                        <tr>

                                            <td>

                                                <img src="<%= request.getContextPath()%>/images/<%= getEventImage(event.getEventCategory())%>"
                                                     alt="<%= escapeHtml(event.getEventTitle())%>"
                                                     width="100%"
                                                     height="180" />

                                                <h2>
                                                    <%= escapeHtml(event.getEventTitle())%>
                                                </h2>

                                                <p>
                                                    📅 <%= formattedDate%>

                                                    &nbsp;&nbsp;

                                                    📍 <%= escapeHtml(event.getEventLocation())%>
                                                </p>

                                                <p>

                                                    <strong>Free</strong>

                                                    | <%= escapeHtml(event.getEventCategory())%>

                                                </p>

                                                <p align="right">

                                                    <a href="<%= request.getContextPath()%>/StudentServlet?action=details&amp;id=<%= URLEncoder.encode(event.getEventID(), "UTF-8")%>">

                                                        View Details

                                                    </a>

                                                </p>

                                            </td>

                                        </tr>

                                    </table>

                                </article>

                            </td>

                            <%
                                if (index % 2 == 1
                                        || index == eventList.size() - 1) {
                            %>

                        </tr>

                        <%
                                }

                                index++;
                            }
                        %>

                    </tbody>

                </table>

                <p id="no-events" hidden>
                    No events found.
                </p>

            </section>

        </main>

        <script>

            const container =
                    document.getElementById("event-container");

            const eventCards = Array.from(
                    container.querySelectorAll(".event-cell")
                    );

            // Search and filter events
            function filterEvents() {

                const search = document
                        .getElementById("search-event")
                        .value.toLowerCase().trim();

                const category =
                        document.getElementById("category").value;

                const date =
                        document.getElementById("event-date").value;

                container.innerHTML = "";

                let row;
                let count = 0;

                eventCards.forEach(function (card) {

                    const matchSearch =
                            card.dataset.name.toLowerCase().includes(search)
                            || card.dataset.location.toLowerCase().includes(search);

                    const matchCategory =
                            category === ""
                            || card.dataset.category.toLowerCase() === category;

                    const matchDate =
                            date === "" || card.dataset.date === date;

                    if (matchSearch && matchCategory && matchDate) {

                        if (count % 2 === 0) {

                            row = document.createElement("tr");
                            container.appendChild(row);

                        }

                        row.appendChild(card);

                        count++;
                    }

                });

                document.getElementById("no-events").hidden =
                        count !== 0;
            }

            // Reset filters
            function resetFilter() {

                document.getElementById("search-event").value = "";
                document.getElementById("category").value = "";
                document.getElementById("event-date").value = "";

                filterEvents();
            }

            filterEvents();

        </script>

    </body>

</html>
