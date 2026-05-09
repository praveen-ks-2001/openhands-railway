#!/usr/bin/env bash
# OpenHands Railway entrypoint — runs nginx (basic-auth) in front of uvicorn.

set -e

PORT="${PORT:-3000}"
INTERNAL_PORT="${INTERNAL_PORT:-3001}"

if [[ -z "${BASIC_AUTH_USER}" || -z "${BASIC_AUTH_PASSWORD}" ]]; then
    echo "[start.sh] ERROR: BASIC_AUTH_USER and BASIC_AUTH_PASSWORD must be set."
    echo "[start.sh] Refusing to start an unauthenticated public service."
    exit 1
fi

echo "[start.sh] generating htpasswd for user '${BASIC_AUTH_USER}'"
htpasswd -bc /etc/nginx/.htpasswd "${BASIC_AUTH_USER}" "${BASIC_AUTH_PASSWORD}" >/dev/null

echo "[start.sh] rendering nginx config (public=${PORT}, upstream=${INTERNAL_PORT})"
sed -i "s/__PORT__/${PORT}/g; s/__INTERNAL_PORT__/${INTERNAL_PORT}/g" /etc/nginx/conf.d/openhands.conf

# Forward signals to children so Railway's container shutdown is clean.
trap 'echo "[start.sh] caught signal, stopping"; kill 0 2>/dev/null; exit 0' INT TERM

echo "[start.sh] starting nginx"
nginx -g 'daemon off;' &

echo "[start.sh] starting uvicorn on 127.0.0.1:${INTERNAL_PORT}"
# OpenHands' upstream entrypoint sets up enduser/Docker socket — we skip it.
# SANDBOX_USER_ID/RAILWAY_RUN_UID=0 means we're already root with full perms.
exec uvicorn openhands.server.listen:app --host 127.0.0.1 --port "${INTERNAL_PORT}" &
UVICORN_PID=$!

# Exit when either child dies so Railway sees the failure and restarts.
wait -n
echo "[start.sh] one child exited; tearing down"
kill 0 2>/dev/null
exit 1
