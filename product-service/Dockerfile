# ---- Stage 1 : build avec Maven ----
FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /build

# Cache des dépendances : on copie le pom seul d'abord
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Puis le code source et le build
COPY src ./src
RUN mvn clean package -DskipTests -B

# ---- Stage 2 : runtime léger ----
# eclipse-temurin:17-jre-jammy = Ubuntu 22.04 minimal + JRE 17
# (Alpine n'est pas publié officiellement pour ARM64 par Temurin)
FROM eclipse-temurin:17-jre-jammy
WORKDIR /app

# Sécurité : utilisateur non-root
RUN groupadd -r spring && useradd -r -g spring spring
USER spring:spring

COPY --from=builder /build/target/product-service.jar app.jar

EXPOSE 8080

# Healthcheck via l'actuator Spring Boot (wget est dispo dans l'image jammy)
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s \
  CMD wget --no-verbose --tries=1 --spider http://localhost:8080/actuator/health || exit 1

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
