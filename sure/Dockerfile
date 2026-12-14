FROM ghcr.io/we-promise/sure:stable@sha256:028986bfc868cd3d3ba58a82b85aa741700ecf7d3a1da29e2592f3278c533913

ARG BUILD_VERSION
ENV APP_VERSION=${BUILD_VERSION}

ARG BUILD_REPOSITORY
ENV APP_REPOSITORY=${BUILD_REPOSITORY}

USER root

ENV DEBIAN_FRONTEND=noninteractive

# Apply current Debian security updates and install the HA helpers.
RUN apt-get update \
    && apt-get upgrade -y \
    && apt-get install -y --no-install-recommends jq gosu supervisor \
    && rm -rf /var/lib/apt/lists/*

COPY run.sh /usr/local/bin/run.sh
COPY supervisord.conf /etc/supervisor/conf.d/sure.conf
RUN chmod +x /usr/local/bin/run.sh \
    && mkdir -p /data/storage \
    && chown -R 1000:1000 /data

LABEL org.opencontainers.image.licenses=AGPL-3.0

HEALTHCHECK --interval=30s --timeout=5s --start-period=120s --retries=3 \
    CMD curl -fsS http://127.0.0.1:3000/up || exit 1

WORKDIR /rails
ENTRYPOINT ["/usr/local/bin/run.sh"]
CMD ["./bin/rails", "server"]
