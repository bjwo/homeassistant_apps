#!/usr/bin/env bash
set -euo pipefail

CONFIG_PATH=/data/options.json

if [ ! -f "$CONFIG_PATH" ]; then
    echo "[ERROR] Missing $CONFIG_PATH" >&2
    exit 1
fi

get() {
    jq -r --arg key "$1" '.[$key] | if . == null then "" else tostring end' "$CONFIG_PATH"
}

SECRET_KEY_BASE=$(get secret_key_base)
POSTGRES_PASSWORD=$(get postgres_password)

if [ -z "$SECRET_KEY_BASE" ]; then
    echo "[ERROR] secret_key_base is required. Generate one with: openssl rand -hex 64" >&2
    exit 1
fi
if [ -z "$POSTGRES_PASSWORD" ]; then
    echo "[ERROR] postgres_password is required." >&2
    exit 1
fi

export SECRET_KEY_BASE
export POSTGRES_PASSWORD
export POSTGRES_USER="$(get postgres_user)"
export POSTGRES_DB="$(get postgres_db)"
export DB_HOST="$(get postgres_host)"
export DB_PORT="$(get postgres_port)"

REDIS_URL_VALUE="$(get redis_url)"
REDIS_PASSWORD_VALUE="$(get redis_password)"
if [ -n "$REDIS_PASSWORD_VALUE" ]; then
    case "$REDIS_URL_VALUE" in
        *"@"*) ;;  # credentials already present in the URL
        redis://*)
            REDIS_URL_VALUE="redis://:${REDIS_PASSWORD_VALUE}@${REDIS_URL_VALUE#redis://}"
            ;;
        rediss://*)
            REDIS_URL_VALUE="rediss://:${REDIS_PASSWORD_VALUE}@${REDIS_URL_VALUE#rediss://}"
            ;;
        *)
            echo "[ERROR] redis_url must start with redis:// or rediss://" >&2
            exit 1
            ;;
    esac
fi
export REDIS_URL="$REDIS_URL_VALUE"

export SELF_HOSTED="$(get self_hosted)"
export ONBOARDING_STATE="$(get onboarding_state)"
export RAILS_FORCE_SSL="$(get rails_force_ssl)"
export RAILS_ASSUME_SSL="$(get rails_assume_ssl)"
export PORT=3000
export BINDING=0.0.0.0

APP_DOMAIN="$(get app_domain)"
if [ -n "$APP_DOMAIN" ]; then export APP_DOMAIN; fi

OPENAI_ACCESS_TOKEN="$(get openai_access_token)"
if [ -n "$OPENAI_ACCESS_TOKEN" ]; then export OPENAI_ACCESS_TOKEN; fi

OPENAI_MODEL="$(get openai_model)"
if [ -n "$OPENAI_MODEL" ]; then export OPENAI_MODEL; fi

SIDEKIQ_GRACE="$(get sidekiq_cron_grace_period_seconds)"
if [ -n "$SIDEKIQ_GRACE" ]; then export SIDEKIQ_CRON_GRACE_PERIOD_SECONDS="$SIDEKIQ_GRACE"; fi

# Persist Active Storage under /data so it survives app updates.
mkdir -p /data/storage
chown -R 1000:1000 /data
rm -rf /rails/storage
ln -s /data/storage /rails/storage

# jemalloc reduces memory fragmentation. The upstream entrypoint sets it too;
# we need it here because the web and worker processes are started by supervisor.
JEMALLOC="/usr/lib/$(uname -m)-linux-gnu/libjemalloc.so.2"
if [ -f "$JEMALLOC" ]; then
    export LD_PRELOAD="${LD_PRELOAD:+${LD_PRELOAD}:}${JEMALLOC}"
fi

echo "[INFO] Running ${APP_REPOSITORY:-https://github.com/bjwo/homeassistant_apps} Sure app version: ${APP_VERSION:-unknown}"

# Prepare the schema once before either process starts. Sidekiq needs the
# database ready, and two concurrent db:prepare runs would race.
gosu 1000:1000 /rails/bin/rails db:prepare

echo "[INFO] Starting Sure web and worker on port 3000"
exec /usr/bin/supervisord -c /etc/supervisor/supervisord.conf
