FROM docker.openhands.dev/openhands/openhands:1.7.0

USER root

RUN apt-get update \
 && apt-get install -y --no-install-recommends tmux curl nginx apache2-utils \
 && rm -rf /var/lib/apt/lists/* \
 && rm -f /etc/nginx/sites-enabled/default

COPY nginx.conf /etc/nginx/conf.d/openhands.conf
COPY start.sh /usr/local/bin/start.sh
RUN chmod +x /usr/local/bin/start.sh

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=10s --start-period=180s --retries=5 \
  CMD curl -fsS -u "${BASIC_AUTH_USER:-x}:${BASIC_AUTH_PASSWORD:-x}" http://127.0.0.1:${PORT:-3000}/ || exit 1

ENTRYPOINT []
CMD ["/usr/local/bin/start.sh"]
