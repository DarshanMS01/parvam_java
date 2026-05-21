package com.careermind.config;

import com.careermind.service.JwtService;
import jakarta.servlet.*;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.io.IOException;

@Component
public class JwtFilter implements Filter {

    @Autowired
    private JwtService jwtService;

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        String path = httpRequest.getRequestURI();

        // Only secure /api/agent/* and /api/resume/*
        // Allow all other requests (such as JSP pages, register, login, static assets, etc.)
        if (path.startsWith("/api/agent/") || path.startsWith("/api/resume/")) {
            String authHeader = httpRequest.getHeader("Authorization");
            
            if (authHeader == null || !authHeader.startsWith("Bearer ")) {
                httpResponse.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                httpResponse.setContentType("application/json");
                httpResponse.getWriter().write("{\"msg\": \"No token, authorization denied\"}");
                return;
            }

            String token = authHeader.substring(7);
            Long userId = jwtService.extractUserId(token);
            
            if (userId == null) {
                httpResponse.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                httpResponse.setContentType("application/json");
                httpResponse.getWriter().write("{\"msg\": \"Token is not valid\"}");
                return;
            }

            // Set user attribute in request, mimicking "req.user = decoded.user" in Express
            httpRequest.setAttribute("userId", userId);
        }

        chain.doFilter(request, response);
    }
}
