package com.example.demo.controller;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.web.bind.annotation.*;

import com.example.demo.entity.Course;
import com.example.demo.entity.User;
import com.example.demo.service.JwtService;
import com.example.demo.service.LearningService;
import com.example.demo.service.UserService;

import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/users")
@CrossOrigin(origins = "*")
public class UserController {

    @Autowired
    private UserService userService;

    @Autowired
    private JwtService jwtService;

    @Autowired
    private LearningService learningService;

    @GetMapping
    public List<User> getAllUsers() {
        return userService.getAllUsers();
    }

    @GetMapping("/{id}")
    public User getUserById(@PathVariable Long id) {
        return userService.getUserById(id);
    }

    @PostMapping("/add")
    public User createUser(@RequestBody User user) {
        System.out.println("Received user registration request: " + user);
        return userService.createUser(user);
    }

    @PostMapping("/create-test-user")
    public ResponseEntity<?> createTestUser(@RequestBody Map<String, String> userData) {
        try {
            String email = userData.get("email");
            String password = userData.get("password");
            String username = userData.get("username");

            if (email == null || password == null || username == null) {
                return ResponseEntity.badRequest().body("Email, password, and username are required");
            }

            // Check if user already exists
            User existingUser = userService.getUserByEmail(email);
            if (existingUser != null) {
                return ResponseEntity.badRequest().body("User with this email already exists");
            }

            // Create new user
            User newUser = new User();
            newUser.setEmail(email);
            newUser.setPassword(password); // Password will be encoded by UserService
            newUser.setUsername(username);

            User savedUser = userService.createUser(newUser);
            System.out.println("Test user created successfully: " + savedUser.getEmail());

            return ResponseEntity.ok(Map.of(
                "message", "Test user created successfully",
                "user", Map.of(
                    "id", savedUser.getId(),
                    "username", savedUser.getUsername(),
                    "email", savedUser.getEmail()
                )
            ));
        } catch (Exception e) {
            System.err.println("Error creating test user: " + e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Failed to create test user");
        }
    }

    @PutMapping("/{id}")
    public User updateUser(@PathVariable Long id, @RequestBody User updatedUser) {
        return userService.updateUser(id, updatedUser);
    }

    @DeleteMapping("/{id}")
    public void deleteUser(@PathVariable Long id) {
        userService.deleteUser(id);
    }
    @GetMapping("/details")
    public User getUserByEmail(@RequestParam String email) {
        return userService.getUserByEmail(email);
    }
    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody Map<String, String> credentials) {
        String email = credentials.get("email");
        String password = credentials.get("password");

        System.out.println("Login attempt for email: " + email);

        try {
            // Check if user exists first
            User user = userService.getUserByEmail(email);
            if (user == null) {
                System.out.println("User not found with email: " + email);
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Invalid email or password");
            }

            System.out.println("User found: " + user.getUsername() + ", checking password...");

            // Authenticate user
            User authenticatedUser = userService.authenticateUser(email, password);

            if (authenticatedUser == null) {
                System.out.println("Password mismatch for user: " + email);
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Invalid email or password");
            }

            System.out.println("Authentication successful for user: " + email);

            UserDetails userDetails = userService.loadUserByUsername(email);
            String token = jwtService.generateToken(userDetails);
            String refreshToken = jwtService.generateRefreshToken(userDetails);

            Map<String, Object> response = new HashMap<>();
            response.put("token", token);
            response.put("refreshToken", refreshToken);
            response.put("user", Map.of(
                "id", authenticatedUser.getId(),
                "username", authenticatedUser.getUsername(),
                "email", authenticatedUser.getEmail()
            ));

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            System.err.println("Login error: " + e.getMessage());
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Authentication failed: " + e.getMessage());
        }
    }

    @PostMapping("/refresh")
    public ResponseEntity<?> refreshToken(@RequestBody Map<String, String> request) {
        String refreshToken = request.get("refreshToken");

        try {
            if (refreshToken == null || refreshToken.isEmpty()) {
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body("Refresh token is required");
            }

            // Validate the refresh token (basic validation only)
            if (!jwtService.validateToken(refreshToken)) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Invalid refresh token");
            }

            String email = jwtService.extractUsername(refreshToken);
            UserDetails userDetails = userService.loadUserByUsername(email);

            // For refresh tokens, we only check if the user exists and the token is valid
            // We don't check expiration here as refresh tokens are meant to be longer-lived
            if (userDetails == null) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("User not found");
            }

            // Generate new tokens
            String newToken = jwtService.generateToken(userDetails);
            String newRefreshToken = jwtService.generateRefreshToken(userDetails);

            Map<String, Object> response = new HashMap<>();
            response.put("token", newToken);
            response.put("refreshToken", newRefreshToken);

            return ResponseEntity.ok(response);
        } catch (Exception e) {
            System.err.println("Token refresh error: " + e.getMessage());
            e.printStackTrace();
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Token refresh failed: " + e.getMessage());
        }
    }

    @GetMapping("/profile")
    public ResponseEntity<?> getUserProfile(@RequestHeader(value = "Authorization", required = false) String authHeader) {
        try {
            if (authHeader == null || !authHeader.startsWith("Bearer ")) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Authorization header missing or invalid");
            }

            String token = authHeader.substring(7);
            if (!jwtService.validateToken(token)) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Invalid or expired token");
            }

            String email = jwtService.extractUsername(token);
            User user = userService.getUserByEmail(email);

            if (user == null) {
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body("User not found");
            }

            // Get user's enrolled courses count
            UserDetails userDetails = userService.loadUserByUsername(email);
            List<Course> enrolledCourses = learningService.getLearningCourses(user.getId());

            Map<String, Object> profile = new HashMap<>();
            profile.put("id", user.getId());
            profile.put("username", user.getUsername());
            profile.put("email", user.getEmail());
            profile.put("enrolledCoursesCount", enrolledCourses != null ? enrolledCourses.size() : 0);

            return ResponseEntity.ok(profile);
        } catch (Exception e) {
            System.err.println("Error fetching user profile: " + e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Failed to fetch user profile");
        }
    }

    @GetMapping("/debug-auth")
    public ResponseEntity<?> debugAuth(@RequestHeader(value = "Authorization", required = false) String authHeader) {
        Map<String, Object> debugInfo = new HashMap<>();

        try {
            debugInfo.put("timestamp", System.currentTimeMillis());
            debugInfo.put("hasAuthHeader", authHeader != null);

            if (authHeader != null && authHeader.startsWith("Bearer ")) {
                String token = authHeader.substring(7);
                debugInfo.put("tokenLength", token.length());
                debugInfo.put("tokenPrefix", token.substring(0, Math.min(20, token.length())) + "...");

                try {
                    String email = jwtService.extractUsername(token);
                    debugInfo.put("extractedEmail", email);
                    debugInfo.put("tokenValid", jwtService.validateToken(token));

                    User user = userService.getUserByEmail(email);
                    debugInfo.put("userExists", user != null);
                    if (user != null) {
                        debugInfo.put("userId", user.getId());
                        debugInfo.put("username", user.getUsername());
                    }
                } catch (Exception e) {
                    debugInfo.put("tokenError", e.getMessage());
                }
            }

            return ResponseEntity.ok(debugInfo);
        } catch (Exception e) {
            debugInfo.put("error", e.getMessage());
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(debugInfo);
        }
    }

}