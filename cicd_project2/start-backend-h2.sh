#!/bin/bash

echo "Starting Learning Management System Backend with H2 Database"
echo "=========================================================="

echo "Using H2 in-memory database for quick testing..."
echo "✓ No database setup required"
echo "✓ Data will be lost when server stops"
echo ""
echo "Backend will be available at: http://localhost:8082"
echo "H2 Console: http://localhost:8082/h2-console"
echo "Database: testdb (in-memory)"
echo ""
echo "API endpoints:"
echo "  - Health check: http://localhost:8082/actuator/health"
echo "  - Login: http://localhost:8082/api/users/login"
echo "  - Create test user: http://localhost:8082/api/users/create-test-user"
echo ""
echo "Press Ctrl+C to stop the server"
echo ""

cd backend
./mvnw spring-boot:run -Dspring-boot.run.arguments="--spring.profiles.active=test"
