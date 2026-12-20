# Multi-arch (ARM64 + AMD64) lightweight JRE image on Alpine Linux
FROM bellsoft/liberica-openjre-alpine:17.0.19 AS base

LABEL org.opencontainers.image.title="iText DITO SDK Docker" \
      org.opencontainers.image.version="2.4.2" \
      org.opencontainers.image.description="iText DITO SDK PDF Producer API for ARM64/AMD64 local lab environment"

ENV DITO_HOME=/opt/dito \
    DITO_CONFIG_DIR=/opt/dito/config \
    DITO_WORK_DIR=/var/opt/dito \
    DITO_LOG_DIR=/var/log/dito \
    TZ=Asia/Bangkok \
    JAVA_OPTS="-XX:+UseG1GC -XX:MaxRAMPercentage=75.0 -Duser.timezone=Asia/Bangkok"

# hadolint ignore=DL3018
RUN apk add --no-cache tzdata \
    && addgroup -g 10001 -S dito \
    && adduser -u 10001 -S dito -G dito \
    && mkdir -p "${DITO_HOME}" "${DITO_CONFIG_DIR}" "${DITO_WORK_DIR}" "${DITO_LOG_DIR}" \
    && chown -R 10001:10001 "${DITO_HOME}" "${DITO_WORK_DIR}" "${DITO_LOG_DIR}"

WORKDIR ${DITO_HOME}

COPY --chown=10001:10001 ./dito-sdk-docker.jar "${DITO_HOME}/dito-sdk-docker.jar"
COPY --chown=10001:10001 ./config/config-docker.yml "${DITO_CONFIG_DIR}/config-docker.yml"
COPY --chown=10001:10001 ./config/user.config.yml "${DITO_CONFIG_DIR}/user.config.yml"
COPY --chown=10001:10001 --chmod=0755 ./startup.sh "${DITO_HOME}/startup.sh"

USER 10001:10001

EXPOSE 8080 8081

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD ["wget", "-qO", "/dev/null", "http://127.0.0.1:8081/healthcheck"]

CMD ["./startup.sh"]
