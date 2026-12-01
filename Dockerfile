# Render.com (veya Docker destekleyen herhangi bir ücretsiz barındırma) için.
# Veritabanı bağlantısı DATABASE_URL ortam değişkeniyle verilir (ör. Neon ücretsiz PostgreSQL).

FROM eclipse-temurin:21-jdk AS derle
WORKDIR /proje
RUN apt-get update && apt-get install -y --no-install-recommends curl && rm -rf /var/lib/apt/lists/*
COPY . .
RUN sh build.sh

FROM tomcat:10.1-jre21-temurin
RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=derle /proje/ROOT.war /usr/local/tomcat/webapps/ROOT.war
ENV TZ=UTC
EXPOSE 8080
CMD ["catalina.sh", "run"]
