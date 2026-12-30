<%@page contentType="text/html" pageEncoding="UTF-8" session="false"
        import="bean.EventBean, javax.servlet.http.HttpSession" %>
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

    EventBean ev = (EventBean) request.getAttribute("event");
    boolean isEdit = (ev != null);
    String error = (String) request.getAttribute("error");

    String timeValue = "";
    if (isEdit && ev.getEventTime() != null) {
        String t = ev.getEventTime().toString();
        timeValue = t.length() >= 5 ? t.substring(0, 5) : t;
    }
%>
<!doctype html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title><%= isEdit ? "Edit Event" : "Create Event" %> - CampusConnect</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css" />
</head>
<body class="organizer-page organizer-form-page">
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
        <h1><%= isEdit ? "Edit Event" : "Create New Event" %></h1>
        <p class="form-note">All campus events are free admission.</p>

        <% if (error != null) { %>
            <p style="color: red;"><strong><%= escapeHtml(error) %></strong></p>
        <% } %>

        <form class="event-form" action="<%= request.getContextPath() %>/EventServlet" method="post" onsubmit="return validateDeadline();">
            <% if (isEdit) { %>
                <input type="hidden" name="eventID" value="<%= escapeHtml(ev.getEventID()) %>" />
            <% } %>

            <p class="full-width">
                <label for="title">Event Title*:</label>
                <input type="text" id="title" name="title"
                       value="<%= isEdit ? escapeHtml(ev.getEventTitle()) : "" %>" required />
            </p>

            <p class="full-width">
                <label for="description">Event Description*:</label>
                <textarea id="description" name="description" rows="4" required><%= isEdit ? escapeHtml(ev.getEventDesc()) : "" %></textarea>
            </p>

            <p>
                <label for="category">Category*:</label>
                <select id="category" name="category" required>
                    <option value="">Select Category</option>
                    <option value="Seminar" <%= isEdit && "Seminar".equals(ev.getEventCategory()) ? "selected" : "" %>>Seminar</option>
                    <option value="Workshop" <%= isEdit && "Workshop".equals(ev.getEventCategory()) ? "selected" : "" %>>Workshop</option>
                    <option value="Sports" <%= isEdit && "Sports".equals(ev.getEventCategory()) ? "selected" : "" %>>Sports</option>
                    <option value="Cultural" <%= isEdit && "Cultural".equals(ev.getEventCategory()) ? "selected" : "" %>>Cultural</option>
                </select>
            </p>

            <p>
                <label for="location">Location*:</label>
                <input type="text" id="location" name="location"
                       value="<%= isEdit ? escapeHtml(ev.getEventLocation()) : "" %>" required />
            </p>

            <p>
                <label for="date">Event Date*:</label>
                <input type="date" id="date" name="date"
                       value="<%= isEdit && ev.getEventDate() != null ? ev.getEventDate().toString() : "" %>" required />
            </p>

            <p>
                <label for="time">Event Time*:</label>
                <input type="time" id="time" name="time" value="<%= timeValue %>" required />
            </p>

            <p>
                <label for="capacity">Participant Capacity*:</label>
                <input type="number" id="capacity" name="capacity" min="1"
                       value="<%= isEdit ? ev.getParticipantLimit() : "" %>" required />
            </p>

            <p>
                <label for="deadline">Registration Deadline*:</label>
                <input type="date" id="deadline" name="deadline"
                       value="<%= isEdit && ev.getRegistrationDeadline() != null ? ev.getRegistrationDeadline().toString() : "" %>" required />
            </p>

            <p class="form-actions">
                <button type="submit"><%= isEdit ? "Save Changes" : "Create Event" %></button>
                <a href="<%= request.getContextPath() %>/EventServlet?action=list" class="cancel-form-btn">Cancel</a>
            </p>
        </form>
    </main>

    <script>
        function validateDeadline() {
            const date = document.getElementById("date").value;
            const deadline = document.getElementById("deadline").value;
            if (deadline > date) {
                alert("Registration deadline cannot be after the event date.");
                return false;
            }
            return true;
        }
    </script>
</body>
</html>