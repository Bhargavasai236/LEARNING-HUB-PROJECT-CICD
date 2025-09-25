#!/bin/bash

# Test script for authentication endpoints
BASE_URL="http://localhost:8082"

echo "Testing Authentication Endpoints"
echo "================================="

# Test 1: Check if backend is running
echo "1. Testing backend connectivity..."
if curl -s "$BASE_URL/actuator/health" > /dev/null; then
    echo "✓ Backend is running"
else
    echo "✗ Backend is not running on $BASE_URL"
    echo "Please start the backend server first"
    exit 1
fi

# Test 2: Create a test user
echo "2. Creating test user..."
TEST_USER_RESPONSE=$(curl -s -w "%{http_code}" -X POST "$BASE_URL/api/users/create-test-user" \
    -H "Content-Type: application/json" \
    -d '{"email": "test@example.com", "password": "password123", "username": "Test User"}')

if [ "$TEST_USER_RESPONSE" = "200" ]; then
    echo "✓ Test user created successfully"
else
    echo "✗ Failed to create test user. Status: $TEST_USER_RESPONSE"
fi

# Test 3: Test login endpoint with test user
echo "3. Testing login with test user..."
LOGIN_RESPONSE=$(curl -s -w "%{http_code}" -X POST "$BASE_URL/api/users/login" \
    -H "Content-Type: application/json" \
    -d '{"email": "test@example.com", "password": "password123"}' \
    -o /dev/null)

if [ "$LOGIN_RESPONSE" = "200" ]; then
    echo "✓ Login successful with test user"
else
    echo "✗ Login failed. Status: $LOGIN_RESPONSE"
fi

# Test 4: Test login endpoint with wrong password
echo "4. Testing login with wrong password..."
WRONG_PASS_RESPONSE=$(curl -s -w "%{http_code}" -X POST "$BASE_URL/api/users/login" \
    -H "Content-Type: application/json" \
    -d '{"email": "test@example.com", "password": "wrongpassword"}' \
    -o /dev/null)

if [ "$WRONG_PASS_RESPONSE" = "401" ]; then
    echo "✓ Login correctly rejected with wrong password"
else
    echo "✗ Expected 401 for wrong password, got: $WRONG_PASS_RESPONSE"
fi

# Test 5: Test refresh endpoint (should return 400 without refresh token)
echo "5. Testing refresh endpoint..."
REFRESH_RESPONSE=$(curl -s -w "%{http_code}" -o /dev/null -X POST "$BASE_URL/api/users/refresh" \
    -H "Content-Type: application/json" \
    -d '{}')

if [ "$REFRESH_RESPONSE" = "400" ]; then
    echo "✓ Refresh endpoint returns 400 (expected without refresh token)"
else
    echo "✗ Refresh endpoint returned unexpected status: $REFRESH_RESPONSE"
fi

echo ""
echo "Authentication testing completed!"
echo ""
echo "To test in browser:"
echo "1. Start your frontend: cd learning_hub_frontend && npm run dev"
echo "2. Open http://localhost:5173"
echo "3. Try logging in with: test@example.com / password123"
echo ""
echo "If you see 'process is not defined' error:"
echo "1. Copy learning_hub_frontend/.env.example to learning_hub_frontend/.env"
echo "2. Restart your frontend development server"
