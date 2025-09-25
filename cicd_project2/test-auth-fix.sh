#!/bin/bash

echo "🔧 Testing Authentication Fix"
echo "=============================="

# Test 1: Check if backend is running
echo "1. Testing backend health..."
curl -s http://localhost:8082/actuator/health | head -1
echo ""

# Test 2: Test debug endpoint (no auth required)
echo "2. Testing debug endpoint..."
curl -s http://localhost:8082/api/users/debug-auth | head -3
echo ""

# Test 3: Test login
echo "3. Testing login..."
curl -s -X POST http://localhost:8082/api/users/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}' | head -5
echo ""

echo "✅ Authentication Fix Test Complete!"
echo ""
echo "To test the complete flow:"
echo "1. Start frontend: cd learning_hub_frontend && npm run dev"
echo "2. Open browser to http://localhost:5173"
echo "3. Login with test@example.com / password123"
echo "4. Enroll in courses - should NOT logout anymore!"
echo "5. Check /learnings page to see enrolled courses"
