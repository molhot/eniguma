FROM maven:3.9.6-eclipse-temurin-17 AS builder
WORKDIR /app

# unzip & curl インストール
RUN apt-get update && apt-get install -y unzip curl && rm -rf /var/lib/apt/lists/*

# Spring Initializr からプロジェクト取得
# （確実にZIPを返す安定したクエリ）
RUN curl -w "%{http_code}" -sL "https://start.spring.io/starter.zip?type=maven-project&language=java&bootVersion=3.3.4&javaVersion=17&dependencies=web" -o app.zip \
 && file app.zip \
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
