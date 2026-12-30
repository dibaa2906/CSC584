/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package controller;

import dao.FavouriteDAO;

import java.io.IOException;
import java.net.URLEncoder;
import java.sql.SQLException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/FavouriteServlet")
public class FavouriteServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // Check student session
        HttpSession session = request.getSession(false);

        if (session == null
                || !Boolean.TRUE.equals(session.getAttribute("loggedIn"))
                || !"student".equals(session.getAttribute("role"))
                || session.getAttribute("userId") == null) {

            response.sendRedirect(request.getContextPath() + "/login.jsp");

            return;

        }

        // Retrieve student ID and event ID
        String studentID =
                (String) session.getAttribute("userId");

        String eventID = request.getParameter("eventID");

        String action = request.getParameter("action");

        // Validate favourite request
        if (eventID == null
                || eventID.trim().isEmpty()
                || (!"add".equals(action)
                && !"remove".equals(action))) {

            response.sendError(
                    HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid favourite request.");

            return;

        }

        FavouriteDAO favouriteDAO = new FavouriteDAO();

        String result;

        try {

            // Add event to My Interest
            if ("add".equals(action)) {

                result = favouriteDAO.addFavourite(
                        studentID, eventID)
                        ? "saved" : "failed";

            // Remove event from My Interest
            } else {

                result = favouriteDAO.removeFavourite(
                        studentID, eventID)
                        ? "removed" : "notSaved";

            }

        } catch (SQLException ex) {

            getServletContext().log(
                    "FavouriteServlet error", ex);

            result = "failed";

        }

        // Redirect after adding favourite
        if ("add".equals(action)) {

            response.sendRedirect(request.getContextPath()
                    + "/StudentServlet?action=details&id="
                    + URLEncoder.encode(eventID, "UTF-8")
                    + "&msg=" + result);

        // Redirect after removing favourite
        } else {

            response.sendRedirect(request.getContextPath()
                    + "/StudentServlet?action=favourites"
                    + "&msg=" + result);

        }
    }
}