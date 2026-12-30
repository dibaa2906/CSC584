<%-- 
    Document   : my-favourite
    Created on : Dec 31, 2026, 1:16:13 AM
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

    // Retrieve favourite events
    List<EventBean> favouriteEvents =
            (List<EventBean>) request.getAttribute("favouriteEvents");

    if (favouriteEvents == null) {

        response.sendRedirect(request.getContextPath()
                + "/StudentServlet?action=favourites");
        return;
    }

    // Retrieve message
    String message = (String) request.getAttribute("message");
    String error = (String) request.getAttribute("error");

    // Format event date
    SimpleDateFormat dateFormat =
            new SimpleDateFormat("d MMMM yyyy", Locale.ENGLISH);
%>

<!doctype html>
<html lang="en">

    <head>

        <meta charset="UTF-8" />

        <meta name="viewport"
              content="width=device-width, initial-scale=1.0" />

        <title>My Favourite | CampusConnect</title>

        <link rel="stylesheet"
              href="<%= request.getContextPath() %>/css/style.css" />

    </head>

    <body class="student-page student-favourites-page">

        <!-- Navigation Bar -->
        <header>

            <nav>

                <table width="100%" cellpadding="10">

                    <tr>

                        <td width="45%">

                            <div class="brand">

                                <img src="<%= request.getContextPath() %>/images/logo.png"
                                     alt="CampusConnect Logo"
                                     class="logo" />

                                <strong>CampusConnect</strong>

                            </div>

                        </td>

                        <td align="center">

                            <a href="<%= request.getContextPath() %>/StudentServlet?action=events">

                                Explore Events

                            </a>

                        </td>

                        <td align="center">

                            <a href="<%= request.getContextPath() %>/StudentServlet?action=favourites"
                               aria-current="page">

                                My Interest

                            </a>

                        </td>

                        <td align="center">

                            <a href="<%= request.getContextPath() %>/StudentServlet?action=dashboard">

                                My Dashboard

                            </a>

                        </td>

                        <td align="right">

                            <a href="<%= request.getContextPath() %>/LogoutServlet">

                                Log Out

                            </a>

                        </td>

                    </tr>

                </table>

            </nav>

        </header>

        <main>

            <!-- Favourite Events -->
            <section id="favourite-events">

                <h1>My Favourite Events</h1>

                <p>Events that you have saved</p>

                <!-- Success Message -->
                <% if (message != null) { %>

                    <p style="color: green;">

                        <strong>
                            <%= escapeHtml(message) %>
                        </strong>

                    </p>

                <% } %>

                <!-- Error Message -->
                <% if (error != null) { %>

                    <p style="color: red;">

                        <strong>
                            <%= escapeHtml(error) %>
                        </strong>

                    </p>

                <% } %>

                <!-- Favourite Event List -->
                <div id="favourite-list">

                    <% if (favouriteEvents.isEmpty()) { %>

                        <p>No favourite events yet.</p>

                    <% } else {

                        for (EventBean event : favouriteEvents) {

                            String eventDate =
                                    event.getEventDate() == null
                                    ? "-"
                                    : dateFormat.format(event.getEventDate());
                    %>

                        <table border="1"
                               width="100%"
                               cellpadding="15"
                               cellspacing="0">

                            <tr>

                                <!-- Event Information -->
                                <td width="80%">

                                    <h3>

                                        <%= escapeHtml(event.getEventTitle()) %>

                                    </h3>

                                    <p>

                                        <%= eventDate %>

                                        &nbsp; | &nbsp;

                                        <%= escapeHtml(event.getEventLocation()) %>

                                    </p>

                                    <a href="<%= request.getContextPath() %>/StudentServlet?action=details&amp;id=<%= URLEncoder.encode(event.getEventID(), "UTF-8") %>">

                                        View Details

                                    </a>

                                </td>

                                <!-- Remove Favourite -->
                                <td align="center">

                                    <form action="<%= request.getContextPath() %>/FavouriteServlet"
                                          method="post"
                                          onsubmit="return confirm('Are you sure you want to remove this event?');">

                                        <input type="hidden"
                                               name="action"
                                               value="remove" />

                                        <input type="hidden"
                                               name="eventID"
                                               value="<%= escapeHtml(event.getEventID()) %>" />

                                        <button type="submit">

                                            Remove

                                        </button>

                                    </form>

                                </td>

                            </tr>

                        </table>

                        <br />

                    <%
                        }
                    }
                    %>

                </div>

            </section>

        </main>

    </body>

</html>
