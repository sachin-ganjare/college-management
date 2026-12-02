# College Management System

A Spring Boot + MySQL college management application with a simple frontend for managing:

- Students
- Teachers
- Departments
- Courses
- Enrollments

The backend exposes REST APIs under `/api/*`, and the `frontend/` folder contains a static browser UI that consumes those endpoints.

## Tech Stack

- Java 21
- Spring Boot
- Spring Web
- Spring Data JPA
- MySQL
- HTML, CSS, JavaScript

## Project Structure

- `src/main/java/com/example/college_management/` - Spring Boot application code
- `src/main/resources/application.properties` - application and database configuration
- `frontend/` - static frontend pages, styles, and JavaScript

## Features

- CRUD operations for students
- CRUD operations for teachers
- CRUD operations for departments
- CRUD operations for courses
- Create and delete enrollments
- Basic REST error handling
- CORS support for frontend-to-backend access

## Frontend Pages

- `frontend/index.html`
- `frontend/students.html`
- `frontend/teachers.html`
- `frontend/departments.html`
- `frontend/courses.html`
- `frontend/enrollments.html`

## Screenshots

### Frontend View

![Frontend View](./1.%20Frontend%20View.png)

### MySQL Table View

![MySQL Table View](./2.%20MySQL%20Table%20View.png)

## API Endpoints

### Students

- `GET /api/students`
- `GET /api/students/{id}`
- `POST /api/students`
- `PUT /api/students/{id}`
- `DELETE /api/students/{id}`

### Teachers

- `GET /api/teachers`
- `GET /api/teachers/{id}`
- `POST /api/teachers`
- `PUT /api/teachers/{id}`
- `DELETE /api/teachers/{id}`

### Departments

- `GET /api/departments`
- `GET /api/departments/{id}`
- `POST /api/departments`
- `PUT /api/departments/{id}`
- `DELETE /api/departments/{id}`

### Courses

- `GET /api/courses`
- `GET /api/courses/{id}`
- `POST /api/courses`
- `PUT /api/courses/{id}`
- `DELETE /api/courses/{id}`

### Enrollments

- `GET /api/enrollments`
- `GET /api/enrollments/{id}`
- `POST /api/enrollments`
- `DELETE /api/enrollments/{id}`

## Prerequisites

- Java 21
- Maven
- MySQL
- Docker (for building and running the application containers)

## Database Setup

Create a MySQL database named `college_management`, or update the values in `src/main/resources/application.properties`.

Default config:

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/college_management
spring.datasource.username=root
spring.datasource.password=root
```

## Running the Application

### 1. Start MySQL

Make sure MySQL is running and the database is available.

### 2. Run the backend

Using Maven Wrapper:

```bash
./mvnw spring-boot:run
```

On Windows:

```bash
mvnw.cmd spring-boot:run
```

The server runs on `http://localhost:8080`.

### 3. Open the frontend

Open the HTML files in the `frontend/` folder in your browser, or serve them from a static web server if you prefer.

## Docker Deployment

The application uses three Dockerfiles and three containers; Docker Compose is not required:

- `Dockerfile`: builds the Spring Boot backend with a multi-stage Maven/JDK build.
- `Dockerfile.mysql`: uses the official MySQL 8.0 image.
- `Dockerfile.frontend`: serves the static frontend files with Nginx.

Run the following commands from the project root in PowerShell.

### 1. Create a shared network

```powershell
docker network create college-network
```

### 2. Build all three images

```powershell
docker build -f Dockerfile.mysql -t college-management-mysql .
docker build -f Dockerfile -t college-management-backend .
docker build -f Dockerfile.frontend -t college-management-frontend .
```

### 3. Start MySQL

The password below is for local development only. The named volume keeps database files when the container is removed.

```powershell
docker run -d --name college-mysql --network college-network --restart unless-stopped -e MYSQL_ROOT_PASSWORD=root -e MYSQL_DATABASE=college_management -p 3306:3306 -v college_mysql_data:/var/lib/mysql college-management-mysql
```

Wait until MySQL reports that it is ready:

```powershell
docker logs -f college-mysql
```

Press `Ctrl+C` to stop following the logs; this does not stop the container.

### 4. Start the backend

```powershell
docker run -d --name college-backend --network college-network --restart unless-stopped -p 8080:8080 -e "SPRING_DATASOURCE_URL=jdbc:mysql://college-mysql:3306/college_management?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true" -e SPRING_DATASOURCE_USERNAME=root -e SPRING_DATASOURCE_PASSWORD=root college-management-backend
```

### 5. Start the frontend

```powershell
docker run -d --name college-frontend --restart unless-stopped -p 80:80 college-management-frontend
```

Open the frontend at `http://localhost`; it sends API requests to the backend at `http://localhost:8080/api`. If port 80 is already in use, use `-p 8081:80` and open `http://localhost:8081`.

Check running containers and logs:

```powershell
docker ps
docker logs -f college-backend
docker logs -f college-frontend
```

Stop and remove the containers when finished. The database volume is retained:

```powershell
docker stop college-frontend college-backend college-mysql
docker rm college-frontend college-backend college-mysql
docker network rm college-network
```

To delete the MySQL data too, remove the volume explicitly:

```powershell
docker volume rm college_mysql_data
```


## Notes

- JPA is configured with `spring.jpa.hibernate.ddl-auto=update`, so tables are updated automatically on startup.
- SQL logging is enabled in `application.properties`.
- The project uses a package name with an underscore: `com.example.college_management`.
