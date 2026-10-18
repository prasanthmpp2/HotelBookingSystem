package com.hotel;

import java.io.IOException;
import java.security.SecureRandom;
import java.util.Base64;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

@WebFilter("/*")
public class CsrfFilter implements Filter {

    private static final SecureRandom rng = new SecureRandom();

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        if (request instanceof HttpServletRequest) {
            HttpServletRequest req = (HttpServletRequest) request;
            HttpSession session = req.getSession(true);
            Object token = session.getAttribute("csrfToken");
            if (token == null) {
                byte[] b = new byte[24];
                rng.nextBytes(b);
                String t = Base64.getUrlEncoder().withoutPadding().encodeToString(b);
                session.setAttribute("csrfToken", t);
            }
            // expose to JSPs as request attribute
            request.setAttribute("csrfToken", session.getAttribute("csrfToken"));
        }

        chain.doFilter(request, response);
    }

    @Override
    public void destroy() {}
}
