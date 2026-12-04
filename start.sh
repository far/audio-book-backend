#!/bin/bash
# Production launcher, meant to be run under supervisor (do not daemonize).
# Run-as user/group belong in the supervisor program config (user=far1d),
# not here: uvicorn cannot drop privileges itself.
set -euo pipefail

# Project directory
PROJECTDIR=/home/far1d/siamgames/aireader
# App instance
ASGI_APP=app.main:app
# nginx talks to us over this unix socket
SOCKFILE=/tmp/app_aireader.sock
# Credentials and settings (ELEVENLABS_API_KEY, OPENAI_API_KEY, ...).
# See .env.example. Never commit .env.
ENVFILE=.env

# Seconds to let in-flight requests finish on stop/restart.
GRACEFUL_TIMEOUT=120
# Seconds an idle keep-alive connection stays open.
KEEPALIVE_TIMEOUT=5
LOGFILE=log_app.log

# A single worker on purpose: sessions live in process memory
# (InMemorySessionStore), so with several workers a chunk request landing
# on a different worker than the upload would 404. Each worker would also
# load its own ~150MB Piper model. Scale with SYNTHESIS_WORKER_POOL_SIZE.

cd "$PROJECTDIR"

ENV_ARGS=()
if [[ -f $ENVFILE ]]; then
    ENV_ARGS=(--env-file "$ENVFILE")
else
    echo "warning: $PROJECTDIR/$ENVFILE not found, running with Piper only" >&2
fi

# Access and error logs both go to LOGFILE (and nowhere else). Alternatively
# drop the redirect and set stdout_logfile in the supervisor config.
exec .venv/bin/uvicorn "$ASGI_APP" \
    --uds "$SOCKFILE" \
    "${ENV_ARGS[@]}" \
    --proxy-headers \
    --forwarded-allow-ips='*' \
    --timeout-graceful-shutdown "$GRACEFUL_TIMEOUT" \
    --timeout-keep-alive "$KEEPALIVE_TIMEOUT" \
    >>"$LOGFILE" 2>&1
