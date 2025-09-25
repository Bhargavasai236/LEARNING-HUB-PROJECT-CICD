#!/bin/bash

echo "Starting Learning Management System Backend"
echo "=========================================="

# Check if MySQL is running
echo "1. Checking MySQL connectivity..."
if nc -z host.docker.internal 3306 2>/dev/null; then
    echo "✓ MySQL is accessible on host.docker.internal:3306"
else
    echo "✗ MySQL is not accessible on host.docker.internal:3306"
    echo "Please ensure MySQL is running and accessible"
    echo "You can start MySQL using: sudo systemctl start mysql (Linux)"
    echo "Or install MySQL if not already installed"
    exit 1
fi

# Test database connection
echo "2. Testing database connection..."
cd backend
if ./mvnw test -Dtest=DatabaseConnectionTest 2>/dev/null; then
    echo "✓ Database connection successful"
else
    echo "✗ Database connection failed"
    echo "Please check your MySQL credentials and database configuration"
    echo "Current config expects: host.docker.internal:3306, user: root, password: puru8975"
    exit 1
fi

# Start the backend server
echo "3. Starting backend server..."
echo "Backend will be available at: http://localhost:8082"
echo "API endpoints:"
echo "  - Health check: http://localhost:8082/actuator/health"
echo "  - Login: http://localhost:8082/api/users/login"
echo "  - Create test user: http://localhost:8082/api/users/create-test-user"
echo ""
echo "Press Ctrl+C to stop the server"
echo ""

./mvnw spring-boot:run
