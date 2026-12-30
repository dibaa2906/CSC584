<%-- 
    Document   : event-details
    Created on : Dec 31, 2026, 1:13:13 AM
    Author     : farraaleeya
--%>

<%@page contentType="text/html" pageEncoding="UTF-8" session="false"
        import="java.sql.Date,java.time.LocalDate,java.text.SimpleDateFormat,java.util.Locale,bean.EventBean,javax.servlet.http.HttpSession" %>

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

    // Retrieve selected event
    EventBean event = (EventBean) request.getAttribute("event");

    if (event == null) {
        response.sendRedirect(request.getContextPath()
                + "/StudentServlet?action=events");
        return;
    }

    // Retrieve registration and favourite information
    String registrationStatus
            = (String) request.getAttribute("registrationStatus");

    boolean isRegistered
            = "Registered".equalsIgnoreCase(registrationStatus);

    boolean isWaitlisted
            = "Waitlisted".equalsIgnoreCase(registrationStatus);

    boolean isFavourite
            = Boolean.TRUE.equals(request.getAttribute("isFavourite"));

    // Retrieve message
    String message = (String) request.getAttribute("message");
    String error = (String) request.getAttribute("error");

    // Check event date and registration deadline
    Date today = Date.valueOf(LocalDate.now());

    boolean isExpired = event.getEventDate() != null
            && event.getEventDate().before(today);

    boolean isClosed = event.getRegistrationDeadline() != null
            && event.getRegistrationDeadline().before(today);

    boolean isPublished
            = "Published".equalsIgnoreCase(event.getEventStatus());

    // Format date and time
    SimpleDateFormat dateFormat
            = new SimpleDateFormat("d MMMM yyyy", Locale.ENGLISH);

    SimpleDateFormat timeFormat
            = new SimpleDateFormat("h:mm a", Locale.ENGLISH);

    String eventDate = event.getEventDate() == null
            ? "-" : dateFormat.format(event.getEventDate());

    String eventTime = event.getEventTime() == null
            ? "-" : timeFormat.format(event.getEventTime());

    String registrationDeadline = event.getRegistrationDeadline() == null
            ? "-" : dateFormat.format(event.getRegistrationDeadline());
%>

<!doctype html>
<html lang="en">

    <head>

        <meta charset="UTF-8" />

        <meta name="viewport"
              content="width=device-width, initial-scale=1.0" />

        <title>Event Details | CampusConnect</title>

        <link rel="stylesheet"
              href="<%= request.getContextPath()%>/css/style.css" />

    </head>

    <body class="student-page student-details-page">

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

                <a href="<%= request.getContextPath()%>/StudentServlet?action=events">
                    &larr; Back to Discovery Events
                </a>

            </p>

            <!-- Success Message -->
            <% if (message != null) {%>

            <p style="color: green;">
                <strong><%= escapeHtml(message)%></strong>
            </p>

            <% } %>

            <!-- Error Message -->
            <% if (error != null) {%>

            <p style="color: red;">
                <strong><%= escapeHtml(error)%></strong>
            </p>

            <% }%>

            <!-- Selected Event Details -->
            <section id="event-details">

                <table width="100%" cellpadding="20">

                    <tr>

                        <!-- Event Image -->
                        <td width="40%" valign="middle">

                            <img id="event-image"
                                 src="<%= request.getContextPath()%>/images/<%= getEventImage(event.getEventCategory())%>"
                                 alt="<%= escapeHtml(event.getEventTitle())%>"
                                 width="100%" />

                        </td>

                        <!-- Event Information -->
                        <td width="60%" valign="top">

                            <h1 id="event-name">

                                <%= escapeHtml(event.getEventTitle())%>

                            </h1>

                            <p>

                                <span id="event-category">

                                    <%= escapeHtml(event.getEventCategory())%> |

                                </span>

                                <strong>Free</strong>

                            </p>

                            <p id="event-description">

                                <%= escapeHtml(event.getEventDesc())%>

                            </p>

                            <!-- Event Notice -->
                            <% if (isExpired) { %>

                            <p id="event-notice">
                                ⚠ This event has expired.
                            </p>

                            <% } else if (!isPublished || isClosed) { %>

                            <p id="event-notice">
                                ⚠ Registration is closed.
                            </p>

                            <% }%>

                            <!-- Event Information Table -->
                            <table cellpadding="8">

                                <tr>

                                    <td>📅</td>
                                    <td><strong>Date</strong></td>
                                    <td>:</td>

                                    <td id="event-date">
                                        <%= eventDate%>
                                    </td>

                                </tr>

                                <tr>

                                    <td>📍</td>
                                    <td><strong>Location</strong></td>
                                    <td>:</td>

                                    <td id="event-location">

                                        <%= escapeHtml(event.getEventLocation())%>

                                    </td>

                                </tr>

                                <tr>

                                    <td>🕒</td>
                                    <td><strong>Time</strong></td>
                                    <td>:</td>

                                    <td id="event-time">
                                        <%= eventTime%>
                                    </td>

                                </tr>

                                <tr>

                                    <td>⌛</td>
                                    <td><strong>Reg. Deadline</strong></td>
                                    <td>:</td>

                                    <td id="registration-deadline">
                                        <%= registrationDeadline%>
                                    </td>

                                </tr>

                            </table>

                        </td>

                    </tr>

                    <!-- Event Actions -->
                    <tr>

                        <td colspan="2" align="right">

                            <!-- Register Event -->
                            <form action="<%= request.getContextPath()%>/RegistrationServlet"
                                  method="post"
                                  style="display: inline;"
                                  onsubmit="return confirm('Are you sure you want to register for this event?');">

                                <input type="hidden"
                                       name="action"
                                       value="register" />

                                <input type="hidden"
                                       name="eventID"
                                       value="<%= escapeHtml(event.getEventID())%>" />

                                <% if (isRegistered) { %>

                                <button type="button"
                                        id="register-button"
                                        disabled>
                                    Registered
                                </button>

                                <% } else if (isWaitlisted) { %>

                                <button type="button"
                                        id="register-button"
                                        disabled>
                                    Waitlisted
                                </button>

                                <% } else if (isExpired) { %>

                                <button type="button"
                                        id="register-button"
                                        disabled>
                                    Event Expired
                                </button>

                                <% } else if (!isPublished || isClosed) { %>

                                <button type="button"
                                        id="register-button"
                                        disabled>
                                    Registration Closed
                                </button>

                                <% } else { %>

                                <button type="submit"
                                        id="register-button">
                                    Register
                                </button>

                                <% }%>

                            </form>

                            <!-- Add to My Interest -->
                            <form action="<%= request.getContextPath()%>/FavouriteServlet"
                                  method="post"
                                  style="display: inline;">

                                <input type="hidden"
                                       name="action"
                                       value="add" />

                                <input type="hidden"
                                       name="eventID"
                                       value="<%= escapeHtml(event.getEventID())%>" />

                                <% if (isFavourite) { %>

                                <button type="button"
                                        id="interest-button"
                                        disabled>
                                    ♥ Added to My Interest
                                </button>

                                <% } else { %>

                                <button type="submit"
                                        id="interest-button">
                                    ♡ Add to My Interest
                                </button>

                                <% }%>

                            </form>

                        </td>

                    </tr>

                </table>

            </section>

        </main>

    </body>

</html>
