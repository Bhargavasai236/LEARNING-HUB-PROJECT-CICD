#!/bin/bash

echo "Testing Learning Management System Flow"
echo "======================================"

# Test 1: Check if backend is running
echo "1. Testing backend health..."
curl -s http://localhost:8082/actuator/health | head -1
echo ""

# Test 2: Test login endpoint (should work without auth)
echo "2. Testing login endpoint..."
curl -s -X POST http://localhost:8082/api/users/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password"}' | head -5
echo ""

# Test 3: Test course listing (should work without auth)
echo "3. Testing course listing..."
curl -s http://localhost:8082/api/courses | head -5
echo ""

# Test 4: Test learning endpoint without auth (should fail with 403)
echo "4. Testing learning endpoint without auth (should fail)..."
curl -s -w "Status: %{http_code}\n" http://localhost:8082/api/learning/1
echo ""

echo "Flow Test Complete!"
echo ""
echo "To test the complete flow:"
echo "1. Start the frontend: cd learning_hub_frontend && npm run dev"
echo "2. Open browser to http://localhost:5173"
echo "3. Register a new user or login"
echo "4. Enroll in some courses"
echo "5. Navigate to /learnings to see enrolled courses"
