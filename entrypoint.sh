#!/bin/sh
# Vikunja Railway entrypoint.
# Derives the listen interface from Railway's injected PORT and the
# public URL from the live Railway domain on every boot (the domain can
# attach after the first boot), runs migrations, seeds the admin user
# once, then execs the web server.
set -e
mkdir -p /data/files
export VIKUNJA_SERVICE_INTERFACE=":${PORT:-8080}"
if [ -n "$RAILWAY_PUBLIC_DOMAIN" ]; then
  export VIKUNJA_SERVICE_PUBLICURL="https://${RAILWAY_PUBLIC_DOMAIN}"
fi
# Migrations are idempotent; the CLI user-create is a no-op error once
# the admin exists, so both are safe on every boot.
vikunja migrate
if [ -n "$ADMIN_PASSWORD" ]; then
  if vikunja user create --username admin --email admin@example.com --password "$ADMIN_PASSWORD" 2>/dev/null; then
    echo "Seeded admin user (username: admin)"
  else
    echo "Admin user already exists; skipping seed"
  fi
fi
exec vikunja web
