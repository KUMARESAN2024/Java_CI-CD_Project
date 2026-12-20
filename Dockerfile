FROM eclipse-temurin:21-jre

WORKDIR /app

COPY --from=builder /app/target/*.jar /app/app.jar

RUN groupadd -g 10001 spring && \
    useradd -u 10001 -g spring -s /usr/sbin/nologin spring

USER 10001:10001

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "/app/app.jar"]
