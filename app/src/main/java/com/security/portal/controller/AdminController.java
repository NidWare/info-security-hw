package com.security.portal.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.core.oidc.user.OidcUser;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;

@Controller
@RequestMapping("/admin")
@PreAuthorize("hasRole('ADMIN')")
public class AdminController {

    @GetMapping({"", "/", "/dashboard"})
    public String adminDashboard(Model model, @AuthenticationPrincipal OidcUser user) {
        model.addAttribute("username", user.getPreferredUsername());
        model.addAttribute("email", user.getEmail());
        
        // Mock statistics for demo
        model.addAttribute("totalUsers", 156);
        model.addAttribute("activeUsers", 42);
        model.addAttribute("newRegistrations", 12);
        model.addAttribute("systemHealth", "Operational");
        
        // Mock recent activities
        List<Map<String, String>> activities = new ArrayList<>();
        activities.add(createActivity("User Registration", "user@example.com registered", "5 minutes ago", "success"));
        activities.add(createActivity("Login", "admin@example.com logged in", "10 minutes ago", "info"));
        activities.add(createActivity("Profile Update", "john.doe updated profile", "15 minutes ago", "warning"));
        activities.add(createActivity("Password Change", "jane.smith changed password", "1 hour ago", "info"));
        activities.add(createActivity("Failed Login", "Suspicious login attempt blocked", "2 hours ago", "danger"));
        model.addAttribute("activities", activities);
        
        // Server info
        model.addAttribute("serverTime", LocalDateTime.now().format(DateTimeFormatter.ofPattern("dd.MM.yyyy HH:mm:ss")));
        model.addAttribute("javaVersion", System.getProperty("java.version"));
        model.addAttribute("osName", System.getProperty("os.name"));
        
        return "admin/dashboard";
    }

    @GetMapping("/users")
    public String userManagement(Model model, @AuthenticationPrincipal OidcUser user) {
        model.addAttribute("username", user.getPreferredUsername());
        
        // Mock user list
        List<Map<String, Object>> users = new ArrayList<>();
        users.add(createUser("1", "john.doe", "john.doe@example.com", "USER", true));
        users.add(createUser("2", "jane.smith", "jane.smith@example.com", "USER", true));
        users.add(createUser("3", "admin", "admin@example.com", "ADMIN", true));
        users.add(createUser("4", "bob.wilson", "bob.wilson@example.com", "USER", false));
        users.add(createUser("5", "alice.jones", "alice.jones@example.com", "USER", true));
        model.addAttribute("users", users);
        
        return "admin/users";
    }

    @GetMapping("/settings")
    public String settings(Model model, @AuthenticationPrincipal OidcUser user) {
        model.addAttribute("username", user.getPreferredUsername());
        return "admin/settings";
    }

    private Map<String, String> createActivity(String type, String description, String time, String status) {
        Map<String, String> activity = new HashMap<>();
        activity.put("type", type);
        activity.put("description", description);
        activity.put("time", time);
        activity.put("status", status);
        return activity;
    }

    private Map<String, Object> createUser(String id, String username, String email, String role, boolean active) {
        Map<String, Object> user = new HashMap<>();
        user.put("id", id);
        user.put("username", username);
        user.put("email", email);
        user.put("role", role);
        user.put("active", active);
        return user;
    }
}

