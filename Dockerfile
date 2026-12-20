FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /src
COPY app/ app/
COPY database/migrations/ database/migrations/
COPY database/seed/ database/seed/
RUN mvn -B -f app/pom.xml package
FROM eclipse-temurin:21-jre
COPY --from=build /src/app/target/dt04-0.1.0.jar /app.jar
ENTRYPOINT ["java","-jar","/app.jar"]
