FROM stecklars/dynamic-dns-netcup-api:v7.0.2@sha256:ef6db5a4a2b6741ab6ee4146a2025252c756042b5105420411efca2138047577

ARG BUILD_VERSION
ENV APP_VERSION=${BUILD_VERSION}

ARG BUILD_REPOSITORY
ENV APP_REPOSITORY=${BUILD_REPOSITORY}

# Apply the current Alpine security updates, then install the app's tools.
RUN apk upgrade --no-cache --force-refresh \
    && apk add --no-cache --force-refresh bash jq

# Copy app run script
COPY run.sh /app/run.sh
RUN chmod a+x /app/run.sh

LABEL org.opencontainers.image.licenses=MIT

ENTRYPOINT []
CMD ["/app/run.sh"]
