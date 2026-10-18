package com.hotel;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher("login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        try (Connection con = DBConnection.getConnection()) {

            // CSRF validation
            String csrf = request.getParameter("csrfToken");
            Object sessionCsrf = request.getSession(false) != null ? request.getSession(false).getAttribute("csrfToken") : null;
            if (sessionCsrf == null || csrf == null || !sessionCsrf.equals(csrf)) {
                request.setAttribute("error", "Invalid request (missing token). Please try again.");
                request.getRequestDispatcher("login.jsp").forward(request, response);
                return;
            }

            String sql = "SELECT user_id, full_name, password_hash, role FROM users WHERE email = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                int userId = rs.getInt("user_id");
                String fullName = rs.getString("full_name");
                String stored = rs.getString("password_hash");
                String role = rs.getString("role");

                boolean valid = PasswordUtil.validatePassword(password, stored);

                if (valid) {
                    HttpSession session = request.getSession(true);
                    session.setAttribute("userId", userId);
                    session.setAttribute("userName", fullName);
                    session.setAttribute("userRole", role == null ? "USER" : role);
                    // set reasonable session timeout (30 minutes)
                    session.setMaxInactiveInterval(30 * 60);

                    // set secure HttpOnly JSESSIONID cookie
                    jakarta.servlet.http.Cookie cookie = new jakarta.servlet.http.Cookie("JSESSIONID", session.getId());
                    cookie.setHttpOnly(true);
                    cookie.setPath(request.getContextPath().isEmpty() ? "/" : request.getContextPath());
                    if (request.isSecure()) cookie.setSecure(true);
                    response.addCookie(cookie);

                    if ("ADMIN".equalsIgnoreCase(role)) {
                        response.sendRedirect(request.getContextPath().isEmpty() ? "admin" : request.getContextPath() + "/admin");
                    } else {
                        response.sendRedirect(request.getContextPath().isEmpty() ? "dashboard" : request.getContextPath() + "/dashboard");
                    }
                    return;
                }
            }

            rs.close();
            ps.close();

            request.setAttribute("error", "Invalid email or password.");
            request.getRequestDispatcher("login.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", e.getMessage());
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }
}
