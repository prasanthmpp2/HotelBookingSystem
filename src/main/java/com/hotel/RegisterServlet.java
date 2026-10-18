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

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher("register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        String confirm = request.getParameter("confirm");

        if (fullName == null || email == null || password == null || !password.equals(confirm)) {
            request.setAttribute("error", "Please provide valid details and ensure passwords match.");
            request.getRequestDispatcher("register.jsp").forward(request, response);
            return;
        }

        try (Connection con = DBConnection.getConnection()) {

            // CSRF validation
            String csrf = request.getParameter("csrfToken");
            Object sessionCsrf = request.getSession(false) != null ? request.getSession(false).getAttribute("csrfToken") : null;
            if (sessionCsrf == null || csrf == null || !sessionCsrf.equals(csrf)) {
                request.setAttribute("error", "Invalid request (missing token). Please try again.");
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }

            // Check existing email
            String checkSql = "SELECT user_id FROM users WHERE email = ?";
            PreparedStatement checkPs = con.prepareStatement(checkSql);
            checkPs.setString(1, email);
            ResultSet rs = checkPs.executeQuery();

            if (rs.next()) {
                request.setAttribute("error", "An account with that email already exists.");
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }

            rs.close();
            checkPs.close();

            // Hash password
            String hash = PasswordUtil.generateStrongPasswordHash(password);

            String insertSql = "INSERT INTO users (full_name, email, phone, password_hash, role) VALUES (?, ?, ?, ?, 'USER')";
            PreparedStatement ps = con.prepareStatement(insertSql, PreparedStatement.RETURN_GENERATED_KEYS);
            ps.setString(1, fullName);
            ps.setString(2, email);
            ps.setString(3, phone);
            ps.setString(4, hash);

            ps.executeUpdate();

            ResultSet keys = ps.getGeneratedKeys();
            int userId = 0;

            if (keys.next()) userId = keys.getInt(1);

            keys.close();
            ps.close();

            // Create session
                HttpSession session = request.getSession(true);
                session.setAttribute("userId", userId);
                session.setAttribute("userName", fullName);
                session.setAttribute("userRole", "USER");
                session.setMaxInactiveInterval(30 * 60);

                jakarta.servlet.http.Cookie cookie = new jakarta.servlet.http.Cookie("JSESSIONID", session.getId());
                cookie.setHttpOnly(true);
                cookie.setPath(request.getContextPath().isEmpty() ? "/" : request.getContextPath());
                if (request.isSecure()) cookie.setSecure(true);
                response.addCookie(cookie);

                response.sendRedirect("dashboard");

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", e.getMessage());
            request.getRequestDispatcher("register.jsp").forward(request, response);
        }
    }
}
