FROM maven:3.9.6-eclipse-temurin-17 AS builder
WORKDIR /app

# Spring Initializr からプロジェクトを取得 (Web依存)
RUN curl -s https://start.spring.io/starter.zip \
    -d dependencies=web \
    -d javaVersion=17 \
    -d language=java \
    -d bootVersion=3.3.4 \
    -d packaging=jar \
    -d type=maven-project \
    -o app.zip \
 && unzip app.zip \
 && rm app.zip

# ビルド
RUN mvn clean package -DskipTests

# 実行用イメージ
FROM eclipse-temurin:17-jdk
WORKDIR /app
COPY --from=builder /app/target/*.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
