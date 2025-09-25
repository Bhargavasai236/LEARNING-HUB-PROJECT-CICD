# MySQL Setup Guide for Learning Management System

## Prerequisites

- MySQL Server 8.0 or higher
- Root access to MySQL
- Network access to MySQL from your application

## Installation Options

### Ubuntu/Debian
```bash
sudo apt update
sudo apt install mysql-server
sudo systemctl start mysql
sudo systemctl enable mysql
```

### macOS
```bash
brew install mysql
brew services start mysql
```

### Windows
1. Download MySQL Installer from https://dev.mysql.com/downloads/mysql/
2. Run the installer
3. Start MySQL from Windows Services

## Configuration Steps

### 1. Secure MySQL Installation
```bash
sudo mysql_secure_installation
```

### 2. Create Database and User
```sql
-- Connect to MySQL as root
mysql -u root -p

-- Create database
CREATE DATABASE LMS;

-- Create user (if not exists)
CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED BY 'puru8975';

-- Grant permissions
GRANT ALL PRIVILEGES ON LMS.* TO 'root'@'%';

-- Apply changes
FLUSH PRIVILEGES;

-- Exit
EXIT;
```

### 3. Verify Setup
```bash
# Test connection
mysql -u root -ppuru8975 -h host.docker.internal -e "USE LMS; SELECT 1 AS test;"

# Should return:
# +------+
# | test |
# +------+
# |    1 |
# +------+
```

### 4. Configure Firewall (if needed)
```bash
# Ubuntu/Debian
sudo ufw allow mysql

# macOS (if firewall is enabled)
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --add /usr/local/mysql/data/mysqld.sock
```

## Application Configuration

The application is already configured to use:
- **Host**: `host.docker.internal` (Docker) or `localhost` (local)
- **Port**: `3306`
- **Database**: `LMS`
- **Username**: `root`
- **Password**: `puru8975`

## Testing the Setup

### 1. Run Automated Setup
```bash
chmod +x setup-mysql.sh
./setup-mysql.sh
```

### 2. Test Database Connection
```bash
cd backend
./mvnw test -Dtest=DatabaseConnectionTest
```

### 3. Start Application
```bash
./mvnw spring-boot:run
```

### 4. Verify Endpoints
```bash
chmod +x test-auth.sh
./test-auth.sh
```

## Troubleshooting

### Connection Refused
- Ensure MySQL server is running
- Check firewall settings
- Verify host.docker.internal resolves correctly

### Authentication Failed
- Verify username/password
- Check user permissions
- Ensure user can connect from your IP

### Database Not Found
- Verify database name in configuration
- Check if database was created successfully
- Ensure user has permissions on the database

## Production Considerations

1. **Security**: Use strong passwords and consider SSL
2. **Backup**: Implement regular database backups
3. **Monitoring**: Set up MySQL monitoring
4. **Performance**: Configure connection pooling
5. **High Availability**: Consider MySQL clustering for production

## Docker Alternative

If you prefer Docker for MySQL:

```bash
# Add to docker-compose.yml
services:
  mysql:
    image: mysql:8.0
    container_name: lms-mysql
    environment:
      MYSQL_ROOT_PASSWORD: puru8975
      MYSQL_DATABASE: LMS
    ports:
      - "3306:3306"
    volumes:
      - mysql_data:/var/lib/mysql
    networks:
      - learning-hub-network

volumes:
  mysql_data:
