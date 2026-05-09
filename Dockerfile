FROM docker.openhands.dev/openhands/openhands:1.7.0

USER root

RUN apt-get update \
 && apt-get install -y --no-install-recommends tmux curl \
 && rm -rf /var/lib/apt/lists/*

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=10s --start-period=120s --retries=5 \
  CMD curl -fsS http://127.0.0.1:${PORT:-3000}/ || exit 1

CMD ["sh", "-c", "exec uvicorn openhands.server.listen:app --host 0.0.0.0 --port ${PORT:-3000}"]
