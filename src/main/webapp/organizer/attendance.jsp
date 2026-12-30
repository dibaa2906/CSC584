<%-- 
    Document   : attendance
    Created on : Dec 29, 2026
    Author     : reesya23
--%>

<%@page contentType="text/html" pageEncoding="UTF-8" session="false"
        import="javax.servlet.http.HttpSession, java.util.List, dao.AttendanceDAO.AttendanceRecord" %>
<%
    HttpSession orgSession = request.getSession(false);
    if (orgSession == null
            || !Boolean.TRUE.equals(orgSession.getAttribute("loggedIn"))
            || !"organizer".equals(orgSession.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String eventID = (String) request.getAttribute("eventID");
    if (eventID == null) {
        eventID = "";
    }

    List<AttendanceRecord> attendanceList = (List<AttendanceRecord>) request.getAttribute("attendanceList");
    String error = (String) request.getAttribute("error");

    int totalCount = 0;
    int presentCount = 0;
    int absentCount = 0;

    if (attendanceList != null) {
        totalCount = attendanceList.size();
        for (AttendanceRecord r : attendanceList) {
            if ("Present".equalsIgnoreCase(r.getAttendanceStatus())) {
                presentCount++;
            } else if ("Absent".equalsIgnoreCase(r.getAttendanceStatus())) {
                absentCount++;
            }
        }
    }
%>
<!doctype html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>View Participants &amp; Attendance - CampusConnect</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css" />
</head>

<body class="organizer-page organizer-attendance-page">
    <!-- Navigation Bar -->
    <header>
        <div class="brand">
            <img src="<%= request.getContextPath() %>/images/logo.png" alt="CampusConnect Logo" class="logo" />
            <h2>CampusConnect</h2>
        </div>

        <nav>
            <a href="<%= request.getContextPath() %>/EventServlet?action=dashboard">Dashboard</a> |
            <a href="<%= request.getContextPath() %>/EventServlet?action=list">Manage Events</a> |
            <a href="<%= request.getContextPath() %>/AttendanceServlet?eventID=<%= eventID %>">Participants</a> |
            <a href="<%= request.getContextPath() %>/LogoutServlet">Logout</a>
        </nav>

        <hr />
    </header>

    <main>
        <h1>View Participants &amp; Attendance</h1>
        <p>View and manage registered participants for event: <strong><%= eventID %></strong></p>

        <% if (error != null) { %>
            <p style="color: red;"><%= error %></p>
        <% } %>

        <!-- Attendance Overview -->
        <div class="attendance-tabs">
            <button type="button" id="btnAll" onclick="setStatusFilter('ALL')">
                All Participants (<%= totalCount %>)
            </button>

            <button type="button" id="btnPresent" onclick="setStatusFilter('Present')">
                Present (<%= presentCount %>)
            </button>

            <button type="button" id="btnAbsent" onclick="setStatusFilter('Absent')">
                Absent (<%= absentCount %>)
            </button>
        </div>

        <!-- Search and Filter -->
        <div class="attendance-filters">
            <input
                type="text"
                id="searchInput"
                placeholder="Search participant (name / student ID)..."
                onkeyup="filterTable()"
            />

            <select id="statusDropdown" onchange="filterTable()">
                <option value="ALL">All Attendance Status</option>
                <option value="Registered">Registered</option>
                <option value="Present">Present</option>
                <option value="Absent">Absent</option>
            </select>
        </div>

        <!-- Participant Table -->
        <table id="participantTable" border="1" cellpadding="8" cellspacing="0">
            <thead>
                <tr>
                    <th>No.</th>
                    <th>Student ID</th>
                    <th>Name</th>
                    <th>Email</th>
                    <th>Attendance Status</th>
                    <th>Action</th>
                </tr>
            </thead>

            <tbody id="participantBody">
                <%
                    if (attendanceList == null || attendanceList.isEmpty()) {
                %>
                    <tr>
                        <td colspan="6" style="text-align: center;">No participants found.</td>
                    </tr>
                <%
                    } else {
                        int no = 1;
                        for (AttendanceRecord p : attendanceList) {
                            String status = p.getAttendanceStatus() != null ? p.getAttendanceStatus() : "Registered";
                %>
                    <tr data-status="<%= status %>">
                        <td><%= no++ %></td>
                        <td><%= p.getStudentID() %></td>
                        <td><%= p.getStudentName() %></td>
                        <td><%= p.getStudentEmail() %></td>
                        <td class="attendance-status <%= status.toLowerCase() %>"><%= status %></td>
                        <td>
                            <form action="<%= request.getContextPath() %>/AttendanceServlet" method="post" style="display:inline;">
                                <input type="hidden" name="eventID" value="<%= eventID %>" />
                                <input type="hidden" name="registrationID" value="<%= p.getRegistrationID() %>" />
                                <input type="hidden" name="attendanceStatus" value="Present" />
                                <button type="submit" class="present-btn">Present</button>
                            </form>

                            <form action="<%= request.getContextPath() %>/AttendanceServlet" method="post" style="display:inline;">
                                <input type="hidden" name="eventID" value="<%= eventID %>" />
                                <input type="hidden" name="registrationID" value="<%= p.getRegistrationID() %>" />
                                <input type="hidden" name="attendanceStatus" value="Absent" />
                                <button type="submit" class="absent-btn">Absent</button>
                            </form>
                        </td>
                    </tr>
                <%
                        }
                    }
                %>
            </tbody>
        </table>
    </main>

    <script>
        function setStatusFilter(status) {
            document.getElementById("statusDropdown").value = status;
            filterTable();
        }

        function filterTable() {
            var searchText = document.getElementById("searchInput").value.toUpperCase().trim();
            var selectedStatus = document.getElementById("statusDropdown").value;
            var rows = document.querySelectorAll("#participantBody tr[data-status]");

            rows.forEach(function (row) {
                var studentId = row.cells[1].textContent.toUpperCase();
                var name = row.cells[2].textContent.toUpperCase();
                var status = row.getAttribute("data-status");

                var matchesSearch = studentId.includes(searchText) || name.includes(searchText);
                var matchesStatus = selectedStatus === "ALL" || status === selectedStatus;

                row.style.display = (matchesSearch && matchesStatus) ? "" : "none";
            });

            document.getElementById("btnAll").classList.toggle("active", selectedStatus === "ALL");
            document.getElementById("btnPresent").classList.toggle("active", selectedStatus === "Present");
            document.getElementById("btnAbsent").classList.toggle("active", selectedStatus === "Absent");
        }
    </script>
</body>
</html>