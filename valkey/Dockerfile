FROM valkey/valkey:9.2.2-alpine@sha256:ae04a5023e8dcdcf6aee74542ca38e1e55769bad888e7b2fb99c232b6a63b21a

ARG BUILD_VERSION
ENV APP_VERSION=${BUILD_VERSION}

ARG BUILD_REPOSITORY
ENV APP_REPOSITORY=${BUILD_REPOSITORY}

USER root

# Refresh the Alpine packages that come from the base image and add jq for
# option parsing.
RUN apk upgrade --no-cache --force-refresh \
    && apk add --no-cache --force-refresh bash jq \
    && rm -rf /var/cache/apk/*

COPY run.sh /usr/local/bin/run.sh
RUN chmod +x /usr/local/bin/run.sh

LABEL org.opencontainers.image.licenses=BSD-3-Clause

EXPOSE 6379

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD valkey-cli --no-auth-warning -a "$(jq -r '.requirepass' /data/options.json)" ping | grep -q PONG

WORKDIR /data
ENTRYPOINT ["/usr/local/bin/run.sh"]
