# Docker Setup Guide for Learning Management System

This guide provides instructions for running the Learning Management System using Docker and Docker Compose.

## Prerequisites

- Docker (version 20.10 or later)
- Docker Compose (version 2.0 or later)
- At least 4GB of available RAM
- At least 2GB of available disk space

## Quick Start

### Option 1: Production Setup (MySQL Database)

1. **Start the full stack:**
   ```bash
   docker-compose up -d
   ```

2. **Check the status:**
   ```bash
   docker-compose ps
   ```

3. **View logs:**
   ```bash
   docker-compose logs -f
   ```

4. **Access the application:**
   - Frontend: http://localhost
   - Backend API: http://localhost:8082
   - API Documentation: http://localhost:8082/swagger-ui.html

### Option 2: Development Setup (H2 Database)

1. **Start with development profile:**
   ```bash
   docker-compose --profile dev up -d
   ```

2. **Access additional services:**
   - H2 Database Console: http://localhost:8083
   - H2 TCP Server: localhost:9092

## Services Overview

### Backend Service (Spring Boot)
- **Container**: `learning-hub-backend`
- **Port**: 8082
- **Health Check**: http://localhost:8082/actuator/health
- **Features**:
  - RESTful API endpoints
  - JWT authentication
  - MySQL/H2 database support
  - CORS configuration
  - Health monitoring

### Frontend Service (React + Nginx)
- **Container**: `learning-hub-frontend`
- **Port**: 80
- **Health Check**: http://localhost/health
- **Features**:
  - Single Page Application (SPA)
  - Nginx reverse proxy
  - Gzip compression
  - Static asset caching
  - Security headers

### H2 Database (Development Only)
- **Container**: `learning-hub-h2`
- **Ports**: 8083 (Web Console), 9092 (TCP Server)
- **Features**:
  - In-memory database for development
  - Web-based console
  - TCP server for external connections

## Environment Variables

### Backend Environment Variables
```yaml
SPRING_PROFILES_ACTIVE=external          # Profile for Docker deployment
SPRING_DATASOURCE_URL=jdbc:mysql://host.docker.internal:3306/LMS?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true
SPRING_DATASOURCE_USERNAME=root          # MySQL username
SPRING_DATASOURCE_PASSWORD=puru8975     # MySQL password
JWT_SECRET=mySecureJwtSecretKeyForDevelopment12345678901234567890
SPRING_JPA_HIBERNATE_DDL_AUTO=update   # Auto-update database schema
LOGGING_LEVEL_COM_EXAMPLE_DEMO=DEBUG    # Debug logging level
```

### Frontend Environment Variables
```yaml
REACT_APP_API_BASE_URL=http://localhost:8082  # Backend API URL
REACT_APP_ENVIRONMENT=docker                  # Environment identifier
GENERATE_SOURCEMAP=false                      # Disable source maps for production
```

## Database Configuration

### MySQL Setup (Production)
1. Install MySQL on your host machine
2. Create database: `LMS`
3. Update credentials in `docker-compose.yml` if needed
4. The application will automatically create tables on startup

### H2 Setup (Development)
- No setup required - runs in-memory
- Data persists only during container lifetime
- Access console at http://localhost:8083
- Default credentials: sa / (empty password)

## API Endpoints

### Authentication
- `POST /api/users/login` - User login
- `POST /api/users/register` - User registration
- `POST /api/users/create-test-user` - Create test user
- `GET /api/users/profile` - Get user profile

### Learning Management
- `POST /api/learning` - Enroll in course
- `GET /api/learning/user/{userId}/courses` - Get user's enrolled courses
- `GET /api/courses` - Get all courses
- `GET /api/courses/{courseId}` - Get course details

### Dashboard
- `GET /api/dashboard/stats` - Dashboard statistics
- `GET /api/dashboard/user/{userId}` - User-specific dashboard data

## Troubleshooting

### Common Issues

1. **Port already in use:**
   ```bash
   # Stop existing containers
   docker-compose down

   # Change ports in docker-compose.yml
   # Update ports section for backend and frontend
   ```

2. **Database connection issues:**
   ```bash
   # Check MySQL connectivity
   docker-compose exec backend ./mvnw test -Dtest=DatabaseConnectionTest

   # Or use H2 for development
   docker-compose --profile dev up -d
   ```

3. **Build failures:**
   ```bash
   # Clean and rebuild
   docker-compose build --no-cache

   # Check build logs
   docker-compose build --progress=plain
   ```

4. **Frontend not loading:**
   ```bash
   # Check frontend logs
   docker-compose logs frontend

   # Verify nginx configuration
   docker-compose exec frontend nginx -t
   ```

### Health Checks

1. **Backend health:**
   ```bash
   curl http://localhost:8082/actuator/health
   ```

2. **Frontend health:**
   ```bash
   curl http://localhost/health
   ```

3. **Container status:**
   ```bash
   docker-compose ps
   docker stats
   ```

## Development Workflow

### Making Changes

1. **Modify source code** in your local directories
2. **Rebuild containers:**
   ```bash
   docker-compose build
   docker-compose up -d
   ```

3. **For backend changes:**
   ```bash
   docker-compose build backend
   docker-compose up -d backend
   ```

4. **For frontend changes:**
   ```bash
   docker-compose build frontend
   docker-compose up -d frontend
   ```

### Debugging

1. **Access container shells:**
   ```bash
   # Backend container
   docker-compose exec backend sh

   # Frontend container
   docker-compose exec frontend sh
   ```

2. **View application logs:**
   ```bash
   # All services
   docker-compose logs -f

   # Specific service
   docker-compose logs -f backend
   docker-compose logs -f frontend
   ```

3. **Database access:**
   ```bash
   # MySQL (if using external MySQL)
   mysql -h host.docker.internal -u root -p LMS

   # H2 Console (development)
   # Visit http://localhost:8083
   ```

## Security Considerations

1. **Change default passwords** in production
2. **Use environment-specific secrets** management
3. **Enable HTTPS** in production environment
4. **Configure proper firewall rules**
5. **Regular security updates** for base images

## Performance Optimization

1. **Resource limits** (add to docker-compose.yml):
   ```yaml
   deploy:
     resources:
       limits:
         memory: 1G
       reservations:
         memory: 512M
   ```

2. **Health check optimization:**
   - Adjust intervals based on your needs
   - Use appropriate timeouts

3. **Caching strategies:**
   - Nginx static asset caching is enabled
   - Consider Redis for session storage in production

## Cleanup

1. **Stop all services:**
   ```bash
   docker-compose down
   ```

2. **Remove containers and networks:**
   ```bash
   docker-compose down --volumes --rmi all
   ```

3. **Complete cleanup:**
   ```bash
   docker system prune -a
   docker volume prune
   ```

## Support

For issues and questions:
1. Check the troubleshooting section above
2. Review container logs: `docker-compose logs`
3. Verify configuration files
4. Check Docker and Docker Compose versions

## Production Deployment

For production deployment, consider:
1. Using managed databases (RDS, Cloud SQL)
2. Load balancing and auto-scaling
3. Monitoring and logging solutions
4. Backup strategies
5. Security hardening
6. Environment-specific configurations
