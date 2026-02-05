FROM redis:7-alpine

RUN addgroup -g 1001 -S redis && adduser -S redis -u 1001

USER redis

EXPOSE 6379

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD redis-cli ping || exit 1

CMD ["redis-server"]