# Multi-stage build: build the jar with Maven, then copy it into a slim JRE image

# build
FROM maven:3.8.2-openjdk-16-slim AS builder
ARG VERSION=${VERSION}
WORKDIR /usr/src/app
COPY ./src ./src
COPY *.xml ./

RUN mvn package -Dversion.application=${VERSION}

# release
# openjdk:16-jdk-alpine is gone from Docker Hub; Java 16 bytecode runs on JRE 17
FROM eclipse-temurin:17-jre-alpine
ARG VERSION=${VERSION}
WORKDIR /app
RUN addgroup --system --gid 1000 jaruser \
    && adduser -S -u 1000 -s /bin/false -G jaruser jaruser -D -H \
    && apk add --no-cache dumb-init curl \
    && mkdir -p /logs/reports \
    && chown -R jaruser:jaruser /logs
COPY --chown=jaruser:jaruser \
     --from=builder /usr/src/app/target/sausage-store-${VERSION}.jar ./sausage-store.jar
EXPOSE 8080
# Numeric UID: runAsNonRoot can only verify numeric users
USER 1000:1000
ENTRYPOINT ["dumb-init", "java", "-jar", "-Dmyserver.bindPort=8080", "./sausage-store.jar"]