package com.hotel;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * REST API for dynamic coupon validation and real-time discount calculation
 */
@WebServlet("/api/coupon")
public class CouponApiServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");

        String code = request.getParameter("code");
        String amountParam = request.getParameter("amount");

        PrintWriter out = response.getWriter();

        if (code == null || code.trim().isEmpty()) {
            out.print("{\"valid\":false,\"message\":\"Please enter a coupon code.\"}");
            return;
        }

        code = code.trim().toUpperCase();
        double amount = 0.0;
        try {
            if (amountParam != null && !amountParam.isBlank()) {
                amount = Double.parseDouble(amountParam.trim());
            }
        } catch (NumberFormatException ignored) {}

        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT code, description, discount_percent, max_discount_amount, min_spend, expires_at, active, usage_limit, times_used FROM coupons WHERE code = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, code);
            ResultSet rs = ps.executeQuery();

            if (!rs.next()) {
                rs.close();
                ps.close();
                out.print("{\"valid\":false,\"message\":\"Invalid privilege coupon code.\"}");
                return;
            }

            boolean active = rs.getInt("active") == 1;
            java.sql.Date exp = rs.getDate("expires_at");
            double minSpend = rs.getDouble("min_spend");
            int percent = rs.getInt("discount_percent");
            double maxDiscount = rs.getDouble("max_discount_amount");
            int timesUsed = rs.getInt("times_used");
            Integer usageLimit = rs.getObject("usage_limit") != null ? rs.getInt("usage_limit") : null;
            String desc = rs.getString("description");

            rs.close();
            ps.close();

            if (!active) {
                out.print("{\"valid\":false,\"message\":\"This coupon code is no longer active.\"}");
                return;
            }

            if (exp != null && exp.toLocalDate().isBefore(LocalDate.now())) {
                out.print("{\"valid\":false,\"message\":\"This coupon code has expired.\"}");
                return;
            }

            if (usageLimit != null && timesUsed >= usageLimit) {
                out.print("{\"valid\":false,\"message\":\"This coupon has reached its maximum usage limit.\"}");
                return;
            }

            if (amount > 0 && amount < minSpend) {
                out.printf("{\"valid\":false,\"message\":\"Minimum spend of ₹%.0f required to apply this coupon.\",\"minSpend\":%.2f}", minSpend, minSpend);
                return;
            }

            double discount = (amount * percent) / 100.0;
            if (maxDiscount > 0 && discount > maxDiscount) {
                discount = maxDiscount;
            }

            out.printf("{\"valid\":true,\"code\":\"%s\",\"description\":\"%s\",\"discountPercent\":%d,\"discountAmount\":%.2f,\"maxDiscount\":%.2f,\"message\":\"%d%% privilege discount applied successfully!\"}",
                    ValidationUtil.escapeHtml(code),
                    ValidationUtil.escapeHtml(desc != null ? desc : ""),
                    percent,
                    discount,
                    maxDiscount,
                    percent);

        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"valid\":false,\"message\":\"Verification error: " + ValidationUtil.escapeHtml(e.getMessage()) + "\"}");
        }
    }
}
