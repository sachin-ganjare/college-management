# Backend container instructions (run from the project root).
#
# 1. Create the shared network once.
#    docker network create college-network
#
# 2. Build this image after building the database and frontend images.
#    docker build -f Dockerfile -t college-management-backend .
#
# 3. Start this container after MySQL is ready.
#    docker run -d --name college-backend --network college-network --restart unless-stopped -p 8080:8080 -e "SPRING_DATASOURCE_URL=jdbc:mysql://college-mysql:3306/college_management?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true" -e SPRING_DATASOURCE_USERNAME=root -e SPRING_DATASOURCE_PASSWORD=root college-management-backend
#
# 4. Check backend logs. The frontend is served by its own container.
#    docker logs -f college-backend
# BUILD STAGE: Maven and JDK compile the Spring Boot application.
FROM maven:3.9.6-eclipse-temurin-21 AS build
# Use /app as the working folder inside this build container.
WORKDIR /app

# Copy the Maven project file first so dependency downloads can be cached.
COPY pom.xml .
# Download dependencies before compiling the application.
RUN mvn dependency:go-offline -B

# Copy the Java source code into the build container.
COPY src ./src
# Compile the code and package it as an executable JAR; skip tests in this image build.
RUN mvn clean package -DskipTests

# RUNTIME STAGE: Start fresh with only Java, not Maven or the build tools.
FROM eclipse-temurin:21-jre-alpine
# Use /app as the folder where the application will run.
WORKDIR /app

# Create a restricted user so the application does not run as root.
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
# Run all following container commands as this non-root user.
USER appuser

# Copy the JAR made in the build stage into this smaller runtime image.
COPY --from=build /app/target/college-management-*.jar app.jar

# Document the port used by Spring Boot; this alone does not publish it to the host.
EXPOSE 8080
# Enable JVM container support and limit Java's memory use to 75% of the container limit.
ENV JAVA_OPTS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0"

# Start the packaged Spring Boot application whenever this container starts.
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]
