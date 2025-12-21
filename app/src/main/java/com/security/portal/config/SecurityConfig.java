package com.security.portal.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.authority.mapping.GrantedAuthoritiesMapper;
import org.springframework.security.oauth2.core.oidc.user.OidcUserAuthority;
import org.springframework.security.oauth2.core.user.OAuth2UserAuthority;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.csrf.CookieCsrfTokenRepository;
import org.springframework.security.oauth2.client.web.AuthorizationRequestRepository;
import org.springframework.security.oauth2.client.web.HttpSessionOAuth2AuthorizationRequestRepository;
import org.springframework.security.oauth2.core.endpoint.OAuth2AuthorizationRequest;
import org.springframework.web.cors.CorsConfiguration;
import org.springframework.web.cors.CorsConfigurationSource;
import org.springframework.web.cors.UrlBasedCorsConfigurationSource;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.*;
import java.util.stream.Collectors;

@Configuration
@EnableWebSecurity
@EnableMethodSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
            // CORS Configuration
            .cors(cors -> cors.configurationSource(corsConfigurationSource()))
            
            // CSRF Protection with Cookie-based token repository
            .csrf(csrf -> csrf
                .csrfTokenRepository(CookieCsrfTokenRepository.withHttpOnlyFalse())
            )
            
            // Authorization rules
            .authorizeHttpRequests(auth -> auth
                // Public pages
                .requestMatchers("/", "/home", "/css/**", "/js/**", "/images/**", "/error", "/api/public/**").permitAll()
                // Admin pages - require ADMIN role
                .requestMatchers("/admin/**").hasRole("ADMIN")
                // User pages - require USER or ADMIN role
                .requestMatchers("/dashboard/**", "/profile/**").hasAnyRole("USER", "ADMIN")
                // All other requests need authentication
                .anyRequest().authenticated()
            )
            
            // OAuth2 Login with Keycloak
            .oauth2Login(oauth2 -> oauth2
                .loginPage("/oauth2/authorization/keycloak")
                .defaultSuccessUrl("/dashboard", true)
                .authorizationEndpoint(auth -> auth
                    .authorizationRequestRepository(authorizationRequestRepository())
                )
                .userInfoEndpoint(userInfo -> userInfo
                    .userAuthoritiesMapper(userAuthoritiesMapper())
                )
            )
            
            // Logout configuration with Keycloak
            .logout(logout -> logout
                .logoutSuccessUrl("/")
                .invalidateHttpSession(true)
                .clearAuthentication(true)
                .deleteCookies("JSESSIONID")
            )
            
            // Exception handling
            .exceptionHandling(ex -> ex
                .accessDeniedPage("/error")
            );
        
        return http.build();
    }

    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        CorsConfiguration configuration = new CorsConfiguration();
        // Allow requests from our domains
        configuration.setAllowedOrigins(Arrays.asList(
            "https://secure-portal.local",
            "https://api.secure-portal.local",
            "http://localhost:8080",
            "http://localhost"
        ));
        configuration.setAllowedMethods(Arrays.asList("GET", "POST", "PUT", "DELETE", "OPTIONS"));
        configuration.setAllowedHeaders(Arrays.asList("*"));
        configuration.setAllowCredentials(true);
        configuration.setMaxAge(3600L);
        
        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", configuration);
        return source;
    }

    @Bean
    public AuthorizationRequestRepository<OAuth2AuthorizationRequest> authorizationRequestRepository() {
        // Use session-based repository with explicit session creation
        HttpSessionOAuth2AuthorizationRequestRepository repository = 
            new HttpSessionOAuth2AuthorizationRequestRepository();
        return repository;
    }

    @Bean
    public GrantedAuthoritiesMapper userAuthoritiesMapper() {
        return authorities -> {
            Set<GrantedAuthority> mappedAuthorities = new HashSet<>();
            
            authorities.forEach(authority -> {
                if (authority instanceof OidcUserAuthority oidcUserAuthority) {
                    // Extract roles from Keycloak token
                    Map<String, Object> claims = oidcUserAuthority.getIdToken().getClaims();
                    Collection<String> roles = extractRoles(claims);
                    
                    roles.forEach(role -> {
                        mappedAuthorities.add(new SimpleGrantedAuthority("ROLE_" + role.toUpperCase()));
                    });
                } else if (authority instanceof OAuth2UserAuthority oauth2UserAuthority) {
                    Map<String, Object> attributes = oauth2UserAuthority.getAttributes();
                    Collection<String> roles = extractRoles(attributes);
                    
                    roles.forEach(role -> {
                        mappedAuthorities.add(new SimpleGrantedAuthority("ROLE_" + role.toUpperCase()));
                    });
                }
            });
            
            // Default role if no roles found
            if (mappedAuthorities.isEmpty()) {
                mappedAuthorities.add(new SimpleGrantedAuthority("ROLE_USER"));
            }
            
            return mappedAuthorities;
        };
    }

    @SuppressWarnings("unchecked")
    private Collection<String> extractRoles(Map<String, Object> claims) {
        Set<String> roles = new HashSet<>();
        
        // Extract from realm_access
        if (claims.containsKey("realm_access")) {
            Map<String, Object> realmAccess = (Map<String, Object>) claims.get("realm_access");
            if (realmAccess.containsKey("roles")) {
                roles.addAll((Collection<String>) realmAccess.get("roles"));
            }
        }
        
        // Extract from resource_access for our client
        if (claims.containsKey("resource_access")) {
            Map<String, Object> resourceAccess = (Map<String, Object>) claims.get("resource_access");
            if (resourceAccess.containsKey("secure-portal")) {
                Map<String, Object> clientAccess = (Map<String, Object>) resourceAccess.get("secure-portal");
                if (clientAccess.containsKey("roles")) {
                    roles.addAll((Collection<String>) clientAccess.get("roles"));
                }
            }
        }
        
        // Filter to our application roles
        return roles.stream()
            .filter(role -> role.equalsIgnoreCase("admin") || role.equalsIgnoreCase("user"))
            .collect(Collectors.toSet());
    }
}

