package com.hotel;

import java.text.NumberFormat;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.Locale;
import java.util.regex.Pattern;

import jakarta.servlet.http.HttpServletRequest;

public class ValidationUtil {

    private static final Pattern EMAIL_PATTERN = Pattern.compile(
            "^[a-zA-Z0-9_+&*-]+(?:\\.[a-zA-Z0-9_+&*-]+)*@(?:[a-zA-Z0-9-]+\\.)+[a-zA-Z]{2,7}$"
    );

    private static final Pattern PHONE_PATTERN = Pattern.compile(
            "^[+]?[0-9\\s\\-\\(\\)]{7,25}$"
    );

    public static int parseIntStrict(String s, String paramName) {
        if (s == null || s.trim().isEmpty()) throw new IllegalArgumentException(paramName + " is required");
        try {
            return Integer.parseInt(s.trim());
        } catch (NumberFormatException nfe) {
            throw new IllegalArgumentException(paramName + " must be a valid whole number");
        }
    }

    public static double parseDoubleStrict(String s, String paramName) {
        if (s == null || s.trim().isEmpty()) throw new IllegalArgumentException(paramName + " is required");
        try {
            return Double.parseDouble(s.trim());
        } catch (NumberFormatException nfe) {
            throw new IllegalArgumentException(paramName + " must be a valid number");
        }
    }

    public static boolean isValidEmail(String email) {
        if (email == null || email.isBlank()) return false;
        return EMAIL_PATTERN.matcher(email.trim()).matches();
    }

    public static boolean isValidPhone(String phone) {
        if (phone == null || phone.isBlank()) return true; // optional
        return PHONE_PATTERN.matcher(phone.trim()).matches();
    }

    public static String sanitize(String s, int maxLen) {
        if (s == null) return null;
        String cleaned = s.replaceAll("<.*?>", "");
        cleaned = cleaned.trim();
        if (maxLen > 0 && cleaned.length() > maxLen) return cleaned.substring(0, maxLen);
        return cleaned;
    }

    public static String escapeHtml(String s) {
        if (s == null) return "";
        StringBuilder out = new StringBuilder(Math.max(16, s.length()));
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            switch (c) {
                case '<': out.append("&lt;"); break;
                case '>': out.append("&gt;"); break;
                case '&': out.append("&amp;"); break;
                case '"': out.append("&quot;"); break;
                case '\'': out.append("&#x27;"); break;
                case '/': out.append("&#x2F;"); break;
                default: out.append(c);
            }
        }
        return out.toString();
    }

    public static boolean isValidDate(String s) {
        if (s == null || s.trim().isEmpty()) return false;
        try {
            LocalDate.parse(s.trim());
            return true;
        } catch (DateTimeParseException e) {
            return false;
        }
    }

    public static boolean isValidDateRange(String checkIn, String checkOut) {
        if (!isValidDate(checkIn) || !isValidDate(checkOut)) return false;
        LocalDate in = LocalDate.parse(checkIn.trim());
        LocalDate out = LocalDate.parse(checkOut.trim());
        return out.isAfter(in);
    }

    public static String formatCurrency(double amount) {
        NumberFormat nf = NumberFormat.getNumberInstance(new Locale("en", "IN"));
        nf.setMinimumFractionDigits(2);
        nf.setMaximumFractionDigits(2);
        return "\u20B9" + nf.format(amount);
    }

    public static String getParam(HttpServletRequest req, String name, int maxLen) {
        if (req == null) return null;
        return sanitize(req.getParameter(name), maxLen);
    }
}
