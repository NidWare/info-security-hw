package com.security.portal.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.core.oidc.user.OidcUser;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.*;

@RestController
@RequestMapping("/api")
public class ApiController {

    @GetMapping("/public/health")
    public ResponseEntity<Map<String, Object>> healthCheck() {
        Map<String, Object> response = new HashMap<>();
        response.put("status", "UP");
        response.put("timestamp", LocalDateTime.now().toString());
        response.put("service", "Secure Portal API");
        return ResponseEntity.ok(response);
    }

    @GetMapping("/user/info")
    @PreAuthorize("hasAnyRole('USER', 'ADMIN')")
    public ResponseEntity<Map<String, Object>> getUserInfo(@AuthenticationPrincipal OidcUser user) {
        Map<String, Object> response = new HashMap<>();
        response.put("username", user.getPreferredUsername());
        response.put("email", user.getEmail());
        response.put("name", user.getFullName());
        response.put("emailVerified", user.getEmailVerified());
        return ResponseEntity.ok(response);
    }

    @GetMapping("/admin/stats")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<Map<String, Object>> getAdminStats(@AuthenticationPrincipal OidcUser user) {
        Map<String, Object> response = new HashMap<>();
        response.put("totalUsers", 156);
        response.put("activeUsers", 42);
        response.put("newRegistrations", 12);
        response.put("systemHealth", "Operational");
        response.put("requestedBy", user.getPreferredUsername());
        response.put("timestamp", LocalDateTime.now().toString());
        return ResponseEntity.ok(response);
    }

    @PostMapping("/user/update-profile")
    @PreAuthorize("hasAnyRole('USER', 'ADMIN')")
    public ResponseEntity<Map<String, Object>> updateProfile(
            @AuthenticationPrincipal OidcUser user,
            @RequestBody Map<String, String> profileData) {
        
        Map<String, Object> response = new HashMap<>();
        response.put("success", true);
        response.put("message", "Profile updated successfully");
        response.put("updatedBy", user.getPreferredUsername());
        response.put("timestamp", LocalDateTime.now().toString());
        return ResponseEntity.ok(response);
    }
}

