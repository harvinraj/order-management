# Stage 1: Build executable Spring Boot JAR with Maven Wrapper
FROM eclipse-temurin:21-jdk-jammy AS builder
WORKDIR /workspace

# Copy wrapper and POM first to maximize Docker layer caching
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
RUN chmod +x mvnw && ./mvnw -B -DskipTests dependency:go-offline

# Copy source code and package the JAR
COPY src/ src/
RUN ./mvnw -B -DskipTests package

# Stage 2: Minimal runtime image
FROM eclipse-temurin:21-jre-jammy AS runtime
WORKDIR /app

COPY --from=builder /workspace/target/*.jar oms.jar

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/oms.jar"]
