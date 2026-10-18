package com.hotel;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/admin/coupons")
public class AdminCouponServlet extends HttpServlet {

    public static class CouponRow {
        public int id;
        public String code;
        public int percent;
        public java.sql.Date expires;
        public boolean active;
        public Integer usageLimit;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        Object roleObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userRole") : null;
        if (roleObj == null || !"ADMIN".equals(roleObj)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT coupon_id, code, discount_percent, expires_at, active, usage_limit FROM coupons ORDER BY coupon_id DESC";
            PreparedStatement ps = con.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();

            List<CouponRow> rows = new ArrayList<>();
            while (rs.next()) {
                CouponRow c = new CouponRow();
                c.id = rs.getInt("coupon_id");
                c.code = rs.getString("code");
                c.percent = rs.getInt("discount_percent");
                c.expires = rs.getDate("expires_at");
                c.active = rs.getInt("active") == 1;
                c.usageLimit = rs.getObject("usage_limit") == null ? null : rs.getInt("usage_limit");
                rows.add(c);
            }
            rs.close();
            ps.close();

            request.setAttribute("coupons", rows);
            request.getRequestDispatcher("/admin_coupons.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // CSRF check
        String csrf = request.getParameter("csrfToken");
        Object sessionCsrf = request.getSession(false) != null ? request.getSession(false).getAttribute("csrfToken") : null;
        if (sessionCsrf == null || csrf == null || !sessionCsrf.equals(csrf)) {
            response.sendRedirect(request.getContextPath() + "/admin/coupons");
            return;
        }

        Object roleObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userRole") : null;
        if (roleObj == null || !"ADMIN".equals(roleObj)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");

        try (Connection con = DBConnection.getConnection()) {
            if ("create".equals(action)) {
                try {
                    String code = ValidationUtil.getParam(request, "code", 64);
                    int percent = ValidationUtil.parseIntStrict(request.getParameter("percent"), "percent");
                    String expires = ValidationUtil.getParam(request, "expires", 32);
                    int active = "on".equals(request.getParameter("active")) ? 1 : 0;
                    String usage = ValidationUtil.getParam(request, "usageLimit", 16);
                    Integer usageLimit = null;
                    if (usage != null && !usage.isBlank()) usageLimit = ValidationUtil.parseIntStrict(usage, "usageLimit");

                    if (code == null || code.isBlank() || percent < 0 || percent > 100) {
                        response.sendRedirect(request.getContextPath() + "/admin/coupons");
                        return;
                    }

                    String ins = "INSERT INTO coupons (code, discount_percent, expires_at, active, usage_limit) VALUES (?, ?, ?, ?, ?)";
                    PreparedStatement ps = con.prepareStatement(ins);
                    ps.setString(1, code.trim());
                    ps.setInt(2, percent);
                    if (expires == null || expires.isBlank()) ps.setNull(3, java.sql.Types.DATE); else ps.setDate(3, java.sql.Date.valueOf(expires));
                    ps.setInt(4, active);
                    if (usageLimit == null) ps.setNull(5, java.sql.Types.INTEGER); else ps.setInt(5, usageLimit);
                    ps.executeUpdate();
                    ps.close();
                } catch (IllegalArgumentException iae) {
                    response.sendRedirect(request.getContextPath() + "/admin/coupons");
                    return;
                }

            } else if ("delete".equals(action)) {
                try {
                    int id = ValidationUtil.parseIntStrict(request.getParameter("id"), "id");
                    String del = "DELETE FROM coupons WHERE coupon_id = ?";
                    PreparedStatement ps = con.prepareStatement(del);
                    ps.setInt(1, id);
                    ps.executeUpdate();
                    ps.close();
                } catch (IllegalArgumentException iae) {
                    response.sendRedirect(request.getContextPath() + "/admin/coupons");
                    return;
                }
            } else if ("toggle".equals(action)) {
                try {
                    int id = ValidationUtil.parseIntStrict(request.getParameter("id"), "id");
                    String get = "SELECT active FROM coupons WHERE coupon_id = ?";
                    PreparedStatement gps = con.prepareStatement(get);
                    gps.setInt(1, id);
                    ResultSet grs = gps.executeQuery();
                    boolean act = false;
                    if (grs.next()) act = grs.getInt("active") == 1;
                    grs.close();
                    gps.close();
                    String upd = "UPDATE coupons SET active = ? WHERE coupon_id = ?";
                    PreparedStatement ups = con.prepareStatement(upd);
                    ups.setInt(1, act ? 0 : 1);
                    ups.setInt(2, id);
                    ups.executeUpdate();
                    ups.close();
                } catch (IllegalArgumentException iae) {
                    response.sendRedirect(request.getContextPath() + "/admin/coupons");
                    return;
                }
            }

            response.sendRedirect(request.getContextPath() + "/admin/coupons");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/coupons");
        }
    }
}
