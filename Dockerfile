FROM maven:3.9.9-amazoncorretto-21-al2023 AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn clean package -DskipTests && rm -rf ~/.m2/*

FROM amazoncorretto:21-alpine
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

RUN apk update && apk upgrade && apk add --no-cache bash && \
    rm -rf /var/cache/apk/* /tmp/* /var/tmp/*

WORKDIR /app
COPY --from=build /app/target/*.jar app.jar

USER appuser
ENTRYPOINT ["java", "-jar", "app.jar"]