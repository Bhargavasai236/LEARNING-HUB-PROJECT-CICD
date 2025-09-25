#!/bin/bash

echo "Setting up MySQL for Learning Management System"
echo "=============================================="

# Function to check if MySQL is installed
check_mysql_installed() {
    if command -v mysql &> /dev/null; then
        echo "✓ MySQL client is installed"
        return 0
    else
        echo "✗ MySQL client is not installed"
        return 1
    fi
}

# Function to check if MySQL server is running
check_mysql_running() {
    if pgrep mysqld > /dev/null || pgrep mysql > /dev/null; then
        echo "✓ MySQL server is running"
        return 0
    else
        echo "✗ MySQL server is not running"
        return 1
    fi
}

# Function to setup MySQL
setup_mysql() {
    echo "Setting up MySQL database..."

    # Create database
    mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS LMS;" 2>/dev/null
    if [ $? -eq 0 ]; then
        echo "✓ Database 'LMS' created or already exists"
    else
        echo "✗ Failed to create database. Please ensure MySQL is running and you have root access"
        exit 1
    fi

    # Create user and grant permissions
    mysql -u root -p -e "CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED BY 'puru8975';" 2>/dev/null
    mysql -u root -p -e "GRANT ALL PRIVILEGES ON LMS.* TO 'root'@'%';" 2>/dev/null
    mysql -u root -p -e "FLUSH PRIVILEGES;" 2>/dev/null

    if [ $? -eq 0 ]; then
        echo "✓ User 'root'@'%' created with password 'puru8975'"
        echo "✓ Permissions granted on LMS database"
    else
        echo "✗ Failed to create user or grant permissions"
        exit 1
    fi

    # Test connection
    mysql -u root -ppuru8975 -h host.docker.internal -e "USE LMS; SELECT 1;" 2>/dev/null
    if [ $? -eq 0 ]; then
        echo "✓ Database connection test successful"
    else
        echo "✗ Database connection test failed"
        exit 1
    fi
}

# Main setup process
echo "1. Checking MySQL installation..."
if check_mysql_installed; then
    echo "2. Checking MySQL server status..."
    if check_mysql_running; then
        echo "3. Setting up database and user..."
        setup_mysql
        echo ""
        echo "✅ MySQL setup completed successfully!"
        echo ""
        echo "Database: LMS"
        echo "Host: host.docker.internal"
        echo "Port: 3306"
        echo "Username: root"
        echo "Password: puru8975"
        echo ""
        echo "You can now start the backend with:"
        echo "cd backend && ./mvnw spring-boot:run"
    else
        echo ""
        echo "Please start MySQL server first:"
        echo "  Ubuntu/Debian: sudo systemctl start mysql"
        echo "  macOS: brew services start mysql"
        echo "  Windows: Start MySQL from Services"
        echo ""
        echo "Then run this script again."
        exit 1
    fi
else
    echo ""
    echo "Please install MySQL first:"
    echo "  Ubuntu/Debian: sudo apt update && sudo apt install mysql-server"
    echo "  macOS: brew install mysql"
    echo "  Windows: Download from https://dev.mysql.com/downloads/mysql/"
    echo ""
    echo "Then run this script again."
    exit 1
fi
