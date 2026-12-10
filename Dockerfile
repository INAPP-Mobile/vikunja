# Vikunja — Railway wrapper
#
# Upstream: go-vikunja/vikunja v2.8.0 (AGPL-3.0), official image
# vikunja/vikunja pinned by manifest-list digest (amd64
# sha256:12c860da57e1d354d3a75f01ec6b88acb35ea3a38b213a1b9ecab339d59aa243,
# arm64 sha256:7faf05f6be4b4250b3e7f3d4ef52a9b30d9f3bed758977dadb387a9f3461bc01).
# Digest-only FROM (no tag): Railpack fails to detect a Dockerfile whose
# FROM carries both a tag and a digest, so redeploys would stop building.
#
# WHY A WRAPPER: the upstream image is FROM scratch (no shell), listens
# on a fixed :3456, stores its SQLite DB at /db and attachments under
# ./files, and ships with open registration and upstream Sentry DSNs
# enabled by default. This wrapper copies the single static binary into
# a pinned Alpine base so entrypoint.sh can derive the listen interface
# from Railway's injected PORT and the public URL from the live Railway
# domain on every boot, run migrations, and seed the admin account once
# from the generated ADMIN_PASSWORD. Registration is closed by default
# (VIKUNJA_SERVICE_ENABLEREGISTRATION=false) so a fresh deploy is not an
# open signup form; Sentry reporting to upstream is baked off.
#
# Data: one Railway volume at /data holds the SQLite database
# (/data/vikunja.db) and task attachments (/data/files). The container
# runs as root because Railway mounts volumes root-owned (the upstream
# image's uid 1000 cannot write to them).
#
# Secrets: VIKUNJA_SERVICE_SECRET (session/JWT signing) and
# ADMIN_PASSWORD are the two generated deploy-form fields; neither has
# a usable default upstream, and a per-deploy generated value means no
# two installs share credentials.
#
# No Docker HEALTHCHECK: Railway's external healthcheckPath probes
# /health (upstream's own unauthenticated health endpoint).

# Vikunja v2.8.0
FROM vikunja/vikunja@sha256:35d937baf3b5d5803bed6b9e11d007448b7b536df9e4346dc35551e1072636c3 AS upstream

# Alpine 3.22 (shell + CA certs for the wrapper entrypoint)
FROM alpine@sha256:49340b346798875b5592e5d420241f2f9cfba5f47e62ebb1446a1b34734e898f

LABEL org.opencontainers.image.source="https://github.com/INAPP-Mobile/vikunja"

RUN apk add --no-cache ca-certificates tzdata

COPY --from=upstream /app/vikunja/vikunja /usr/local/bin/vikunja
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Railway volumes are root-owned; state root explicitly.
USER root

# Baked defaults. Interface/public URL are NOT baked: the entrypoint
# derives them from PORT / RAILWAY_PUBLIC_DOMAIN on every boot.
ENV VIKUNJA_DATABASE_TYPE=sqlite \
    VIKUNJA_DATABASE_PATH=/data/vikunja.db \
    VIKUNJA_FILES_BASEPATH=/data/files \
    VIKUNJA_SERVICE_ROOTPATH=/app/vikunja/ \
    VIKUNJA_SERVICE_ENABLEREGISTRATION=false \
    VIKUNJA_SENTRY_ENABLED=false \
    VIKUNJA_SENTRY_FRONTENDENABLED=false \
    GODEBUG=multipathtcp=0 \
    TZ=UTC

EXPOSE 8080

ENTRYPOINT ["/entrypoint.sh"]
