package com.careermind.controller;

import com.careermind.model.User;
import com.careermind.repository.UserRepository;
import com.careermind.service.JwtService;
import jakarta.servlet.http.HttpServletRequest;
import org.mindrot.jbcrypt.BCrypt;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/auth")
public class AuthApiController {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private JwtService jwtService;

    @PostMapping("/register")
    public ResponseEntity<?> register(@RequestBody Map<String, String> request) {
        try {
            String fullName = request.get("fullName");
            String email = request.get("email");
            String password = request.get("password");
            String phone = request.get("phone");
            String college = request.get("college");
            String branch = request.get("branch");
            String yearOfStudy = request.get("yearOfStudy");
            String targetRole = request.get("targetRole");

            if (email == null || email.trim().isEmpty() || password == null || password.trim().isEmpty()) {
                Map<String, String> error = new HashMap<>();
                error.put("msg", "Email and Password are required");
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(error);
            }

            Optional<User> existingUser = userRepository.findByEmail(email);
            if (existingUser.isPresent()) {
                Map<String, String> error = new HashMap<>();
                error.put("msg", "User already exists");
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(error);
            }

            User user = new User();
            user.setFullName(fullName != null ? fullName : "User");
            user.setEmail(email);
            
            // Hashing password using jbcrypt matching Node's bcryptjs
            String salt = BCrypt.gensalt(10);
            user.setPassword(BCrypt.hashpw(password, salt));
            
            user.setPhone(phone);
            user.setCollege(college);
            user.setBranch(branch);
            user.setYearOfStudy(yearOfStudy);
            user.setTargetRole(targetRole);
            user.setJoinedAt(LocalDateTime.now());
            user.setInterviewAttempts(0);

            userRepository.save(user);

            String token = jwtService.generateToken(user.getId());

            Map<String, Object> response = new HashMap<>();
            response.put("token", token);
            
            Map<String, Object> userMap = new HashMap<>();
            userMap.put("id", user.getId());
            userMap.put("fullName", user.getFullName());
            userMap.put("email", user.getEmail());
            userMap.put("phone", user.getPhone());
            userMap.put("college", user.getCollege());
            userMap.put("branch", user.getBranch());
            userMap.put("yearOfStudy", user.getYearOfStudy());
            userMap.put("targetRole", user.getTargetRole());
            userMap.put("resumeURL", user.getResumeURL());
            userMap.put("interviewAttempts", user.getInterviewAttempts());
            userMap.put("joinedAt", user.getJoinedAt().toString());
            response.put("user", userMap);

            return ResponseEntity.ok(response);

        } catch (Exception e) {
            e.printStackTrace();
            Map<String, String> error = new HashMap<>();
            error.put("msg", "Registration failed. Please try again.");
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(error);
        }
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody Map<String, String> request) {
        try {
            String email = request.get("email");
            String password = request.get("password");

            if (email == null || email.trim().isEmpty() || password == null || password.trim().isEmpty()) {
                Map<String, String> error = new HashMap<>();
                error.put("msg", "Email and Password are required");
                return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(error);
            }

            Optional<User> userOpt = userRepository.findByEmail(email);
            if (userOpt.isEmpty()) {
                Map<String, String> error = new HashMap<>();
                error.put("msg", "Account with this email does not exist");
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(error);
            }

            User user = userOpt.get();
            boolean isMatch = BCrypt.checkpw(password, user.getPassword());
            if (!isMatch) {
                Map<String, String> error = new HashMap<>();
                error.put("msg", "Incorrect password. Please try again.");
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(error);
            }

            String token = jwtService.generateToken(user.getId());

            Map<String, Object> response = new HashMap<>();
            response.put("token", token);
            
            Map<String, Object> userMap = new HashMap<>();
            userMap.put("id", user.getId());
            userMap.put("fullName", user.getFullName());
            userMap.put("email", user.getEmail());
            userMap.put("phone", user.getPhone());
            userMap.put("college", user.getCollege());
            userMap.put("branch", user.getBranch());
            userMap.put("yearOfStudy", user.getYearOfStudy());
            userMap.put("targetRole", user.getTargetRole());
            userMap.put("resumeURL", user.getResumeURL());
            userMap.put("interviewAttempts", user.getInterviewAttempts());
            userMap.put("joinedAt", user.getJoinedAt().toString());
            response.put("user", userMap);

            return ResponseEntity.ok(response);

        } catch (Exception e) {
            e.printStackTrace();
            Map<String, String> error = new HashMap<>();
            error.put("msg", "Login failed. Please try again later.");
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(error);
        }
    }

    @GetMapping("/me")
    public ResponseEntity<?> getMe(HttpServletRequest request) {
        try {
            Long userId = (Long) request.getAttribute("userId");
            if (userId == null) {
                Map<String, String> error = new HashMap<>();
                error.put("msg", "Unauthorized");
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(error);
            }

            Optional<User> userOpt = userRepository.findById(userId);
            if (userOpt.isEmpty()) {
                Map<String, String> error = new HashMap<>();
                error.put("msg", "User not found");
                return ResponseEntity.status(HttpStatus.NOT_FOUND).body(error);
            }

            User user = userOpt.get();
            Map<String, Object> response = new HashMap<>();
            
            Map<String, Object> userMap = new HashMap<>();
            userMap.put("id", user.getId());
            userMap.put("fullName", user.getFullName());
            userMap.put("email", user.getEmail());
            userMap.put("phone", user.getPhone());
            userMap.put("college", user.getCollege());
            userMap.put("branch", user.getBranch());
            userMap.put("yearOfStudy", user.getYearOfStudy());
            userMap.put("targetRole", user.getTargetRole());
            userMap.put("resumeURL", user.getResumeURL());
            userMap.put("interviewAttempts", user.getInterviewAttempts());
            userMap.put("joinedAt", user.getJoinedAt().toString());
            response.put("user", userMap);

            return ResponseEntity.ok(response);

        } catch (Exception e) {
            e.printStackTrace();
            Map<String, String> error = new HashMap<>();
            error.put("msg", "Could not fetch user profile.");
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(error);
        }
    }
}
