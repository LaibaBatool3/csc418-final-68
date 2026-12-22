FROM --platform=$BUILDPLATFORM maven:3.9.11-eclipse-temurin-17 AS build
WORKDIR /src
COPY pom.xml .
COPY src src
RUN mvn -B -ntp -DskipTests package

FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=build /src/target/shopcalc.jar app.jar
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["java","-Xmx128m","-jar","app.jar"]
