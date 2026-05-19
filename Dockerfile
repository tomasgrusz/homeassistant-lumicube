ARG BUILD_FROM

FROM maven:3.9.9-eclipse-temurin-16 AS builder
WORKDIR /src
COPY pom.xml ./
COPY src ./src
RUN mvn -q -DskipTests package

FROM ${BUILD_FROM}
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN apk add --no-cache openjdk17-jre bash

WORKDIR /app
COPY --from=builder /src/target/*-jar-with-dependencies.jar /app/lumicube-daemon.jar
COPY rootfs/ /

RUN chmod a+x /etc/services.d/lumicube/run
