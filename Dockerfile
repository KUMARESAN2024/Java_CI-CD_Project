
# ==========================================
# Stage 1: Build Java Application
# ==========================================
FROM maven:3.9-eclipse-temurin-21 AS build

WORKDIR /app

# Copy Maven configuration
COPY pom.xml .

# Download dependencies
RUN mvn -B dependency:go-offline

# Copy application source
COPY src ./src

# Build executable JAR
RUN mvn -B clean package -DskipTests

# ==========================================
# Stage 2: Production Runtime
# ==========================================
FROM eclipse-temurin:21-jre

WORKDIR /app

# Create non-root user
RUN groupadd --system --gid 10001 appgroup && \
    useradd --system --uid 10001 \
    --gid appgroup --no-create-home appuser

# Copy generated JAR from build stage
COPY --from=build --chown=10001:10001 /app/target/*.jar /app/app.jar

# Application port
EXPOSE 8080

# Run as non-root user
USER 10001:10001

# Start application
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
