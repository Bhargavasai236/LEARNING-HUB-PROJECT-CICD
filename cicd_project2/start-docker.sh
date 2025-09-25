#!/bin/bash

echo "Learning Management System - Docker Setup"
echo "========================================="

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

echo "✅ Docker is running"

# Check if Docker Compose is available
if ! command -v docker-compose > /dev/null 2>&1; then
    echo "❌ Docker Compose is not installed."
    exit 1
fi

echo "✅ Docker Compose is available"

# Function to show menu
show_menu() {
    echo ""
    echo "Select deployment option:"
    echo "1) Production (MySQL) - Full stack with MySQL database"
    echo "2) Development (H2) - Full stack with H2 in-memory database"
    echo "3) Backend only - Spring Boot API only"
    echo "4) Frontend only - React frontend only"
    echo "5) Stop all services"
    echo "6) View logs"
    echo "7) Rebuild and restart"
    echo "8) Exit"
    echo ""
    echo "Enter your choice (1-8): "
}

# Function to start production stack
start_production() {
    echo "🚀 Starting production stack (MySQL)..."
    docker-compose up -d
    echo "✅ Production stack started!"
    echo ""
    echo "Services:"
    echo "  Frontend: http://localhost"
    echo "  Backend API: http://localhost:8082"
    echo "  Health Check: http://localhost:8082/actuator/health"
}

# Function to start development stack
start_development() {
    echo "🚀 Starting development stack (H2)..."
    docker-compose --profile dev up -d
    echo "✅ Development stack started!"
    echo ""
    echo "Services:"
    echo "  Frontend: http://localhost"
    echo "  Backend API: http://localhost:8082"
    echo "  H2 Console: http://localhost:8083"
    echo "  Health Check: http://localhost:8082/actuator/health"
}

# Function to start backend only
start_backend() {
    echo "🚀 Starting backend only..."
    docker-compose up -d backend
    echo "✅ Backend started!"
    echo ""
    echo "Services:"
    echo "  Backend API: http://localhost:8082"
    echo "  Health Check: http://localhost:8082/actuator/health"
}

# Function to start frontend only
start_frontend() {
    echo "🚀 Starting frontend only..."
    docker-compose up -d frontend
    echo "✅ Frontend started!"
    echo ""
    echo "Services:"
    echo "  Frontend: http://localhost"
}

# Function to stop all services
stop_services() {
    echo "🛑 Stopping all services..."
    docker-compose down
    echo "✅ All services stopped!"
}

# Function to show logs
show_logs() {
    echo "📋 Showing logs (press Ctrl+C to exit)..."
    docker-compose logs -f
}

# Function to rebuild and restart
rebuild_restart() {
    echo "🔄 Rebuilding and restarting services..."
    docker-compose down
    docker-compose build --no-cache
    docker-compose up -d
    echo "✅ Services rebuilt and restarted!"
}

# Main loop
while true; do
    show_menu
    read choice

    case $choice in
        1)
            start_production
            ;;
        2)
            start_development
            ;;
        3)
            start_backend
            ;;
        4)
            start_frontend
            ;;
        5)
            stop_services
            ;;
        6)
            show_logs
            ;;
        7)
            rebuild_restart
            ;;
        8)
            echo "👋 Goodbye!"
            exit 0
            ;;
        *)
            echo "❌ Invalid option. Please select 1-8."
            ;;
    esac
done
