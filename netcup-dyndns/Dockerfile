FROM stecklars/dynamic-dns-netcup-api:v7.0.1

# Apply the current Alpine security updates, then install the app's tools.
RUN apk upgrade --no-cache \
    && apk add --no-cache bash jq

# Copy app run script
COPY run.sh /app/run.sh
RUN chmod a+x /app/run.sh

ENTRYPOINT []
CMD ["/app/run.sh"]
