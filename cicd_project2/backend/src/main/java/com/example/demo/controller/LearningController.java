package com.example.demo.controller;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import com.example.demo.dto.EnrollRequest;
import com.example.demo.entity.Course;
import com.example.demo.entity.Learning;
import com.example.demo.service.LearningService;

import java.util.*;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/learning")
@CrossOrigin(origins = "*")
public class LearningController {

    @Autowired
    private LearningService learningService;

    @GetMapping("/{userId}")
    public List<Course> getLearningCourses(@PathVariable Long userId) {
        return learningService.getLearningCourses(userId);
    }

    @GetMapping("/user/{userId}/courses")
    public List<Map<String, Object>> getUserEnrolledCourses(@PathVariable Long userId) {
        List<Course> courses = learningService.getLearningCourses(userId);
        if (courses == null) {
            return new ArrayList<>();
        }

        return courses.stream().map(course -> {
            Map<String, Object> courseMap = new HashMap<>();
            courseMap.put("id", course.getId());
            courseMap.put("course_id", course.getId());
            courseMap.put("courseName", course.getCourseName());
            courseMap.put("course_name", course.getCourseName());
            courseMap.put("instructor", course.getTutor());
            courseMap.put("photo", course.getPhoto());
            courseMap.put("p_link", course.getPhoto());
            return courseMap;
        }).collect(Collectors.toList());
    }
    
    @GetMapping
    public List<Learning> getEnrollments() {
        return learningService.getEnrollments();
    }

    @PostMapping
    public String enrollCourse(@RequestBody EnrollRequest enrollRequest) {
    	System.out.println(enrollRequest.getCourseId() +" = "+enrollRequest.getUserId());
        return learningService.enrollCourse(enrollRequest);
    }

    @DeleteMapping("/{id}")
    public void unenrollCourse(@PathVariable Long id) {
        learningService.unenrollCourse(id);
    }
}
