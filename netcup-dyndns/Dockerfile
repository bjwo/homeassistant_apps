FROM stecklars/dynamic-dns-netcup-api:v7.0.1

# Install bash and jq for Home Assistant app options parsing
RUN apk add --no-cache bash jq

# Copy app run script
COPY run.sh /app/run.sh
RUN chmod a+x /app/run.sh

ENTRYPOINT []
CMD ["/app/run.sh"]
