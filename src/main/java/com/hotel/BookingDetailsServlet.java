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

@WebServlet("/bookingDetails")
public class BookingDetailsServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {

		String bid = request.getParameter("bookingId");
		if (bid == null || bid.isEmpty()) {
			response.sendRedirect("dashboard");
			return;
		}

		try (Connection con = DBConnection.getConnection()) {
			int bookingId;
			try {
				bookingId = ValidationUtil.parseIntStrict(bid, "bookingId");
			} catch (IllegalArgumentException iae) {
				response.sendRedirect("dashboard");
				return;
			}

			String sql = "SELECT b.booking_id, b.check_in, b.check_out, b.guests, b.total_amount, b.booking_status, b.coupon_code, b.discount_amount, r.room_type, r.room_number, u.full_name, u.email, u.phone, b.user_id FROM bookings b LEFT JOIN rooms r ON b.room_id = r.room_id LEFT JOIN users u ON b.user_id = u.user_id WHERE b.booking_id = ?";

			PreparedStatement ps = con.prepareStatement(sql);
			ps.setInt(1, bookingId);
			ResultSet rs = ps.executeQuery();

			if (!rs.next()) {
				rs.close();
				ps.close();
				response.sendRedirect("dashboard");
				return;
			}

			int ownerId = rs.getInt("user_id");

			Object uidObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userId") : null;
			Object roleObj = request.getSession(false) != null ? request.getSession(false).getAttribute("userRole") : null;

			if (uidObj == null && (roleObj == null || !"ADMIN".equals(roleObj))) {
				response.sendRedirect("login");
				return;
			}

			int sessionUserId = uidObj == null ? -1 : (Integer) uidObj;
			String role = roleObj == null ? "USER" : (String) roleObj;

			if (!"ADMIN".equals(role) && ownerId != sessionUserId) {
				rs.close();
				ps.close();
				response.sendRedirect("dashboard");
				return;
			}

			request.setAttribute("bookingId", rs.getInt("booking_id"));
			request.setAttribute("checkIn", rs.getString("check_in"));
			request.setAttribute("checkOut", rs.getString("check_out"));
			request.setAttribute("guests", rs.getInt("guests"));
			request.setAttribute("total", rs.getDouble("total_amount"));
			request.setAttribute("status", rs.getString("booking_status"));
			request.setAttribute("coupon", rs.getString("coupon_code"));
			request.setAttribute("discount", rs.getDouble("discount_amount"));
			request.setAttribute("roomType", rs.getString("room_type"));
			request.setAttribute("roomNumber", rs.getString("room_number"));
			request.setAttribute("fullName", rs.getString("full_name"));
			request.setAttribute("email", rs.getString("email"));
			request.setAttribute("phone", rs.getString("phone"));

			rs.close();
			ps.close();

			request.getRequestDispatcher("bookingDetails.jsp").forward(request, response);

		} catch (Exception e) {
			e.printStackTrace();
			response.sendRedirect("dashboard");
		}
	}
}

