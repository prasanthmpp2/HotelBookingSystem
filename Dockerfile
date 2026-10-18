# Build the WAR from source; do not depend on a local target/ directory.
FROM maven:3.9.9-eclipse-temurin-17 AS build
WORKDIR /build
COPY pom.xml .
COPY src ./src
RUN mvn -B -DskipTests clean package

# Run the WAR on Tomcat 10.1 (Jakarta Servlet compatible).
FROM tomcat:10.1-jdk17-temurin
WORKDIR /usr/local/tomcat
RUN rm -rf webapps/*
COPY --from=build /build/target/hotel-booking-system.war webapps/ROOT.war
EXPOSE 8080
CMD ["catalina.sh", "run"]
