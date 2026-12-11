# Deploy and Host

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/vikunja-1?utm_campaign=vikunja)

![Vikunja kanban view](https://raw.githubusercontent.com/INAPP-Mobile/vikunja/main/assets/vikunja-screenshot.png)

Vikunja is the open-source to-do and project manager — a self-hosted Todoist/Trello alternative with list, kanban, Gantt, table and calendar views over the same tasks, plus subtasks, labels, reminders, attachments, CalDAV sync and a full REST API. This template seeds your admin account on first boot with registration closed, so there is no open signup form and no default password to dig out of logs.

What gets deployed:

- **One service** — the official Vikunja v2.8.0 binary, pinned by digest, listening on Railway's injected port.
- **One volume** — SQLite database and task attachments at `/data`.
- **Seeded admin** — sign in as `admin` with the generated password; registration stays closed until you open it.
- **Private by default** — upstream Sentry error reporting is baked off; nothing phones home.

## About Hosting

Vikunja runs as a single always-on service: one static Go binary serves the web UI, the REST API and CalDAV, and runs reminders and cleanup in-process. All state — projects, tasks, attachments, users — lives in a SQLite database and files directory on the persistent volume, which keeps the deployment cheap: no separate database, cache or queue service to run.

The wrapper derives the listen port and public URL from the live Railway environment on every boot, runs migrations automatically, and seeds the admin account once from the generated password. Open registration later with one variable if you want teammates to sign themselves up.

| Setting | Value |
| --- | --- |
| Runtime | Official `vikunja/vikunja` v2.8.0 binary, digest-pinned |
| Plan | Smallest Railway plan is enough |
| Port | Railway's injected `PORT`, derived at boot |
| Persistence | Volume at `/data` (SQLite + attachments) |
| Healthcheck | `/health`, upstream's unauthenticated health endpoint |

## Why Deploy

- **Your tasks stay yours** — projects and history live on your instance, not in a hosted tracker's analytics.
- **Every view, one app** — list, kanban, Gantt, table and calendar, with CalDAV sync for phone task apps.
- **No `:latest`, no open signup** — unlike a stock image deploy, the version is pinned, the admin password and signing secret are generated per deploy, and registration starts closed.
- **Cheap to keep** — one lightweight Go service with SQLite.

## Common Use Cases

- A personal Todoist/TickTick replacement synced across phone and desktop.
- Small-team project boards with kanban/Gantt views, labels, assignees and attachments.
- Household and family task lists with shared projects and reminders.
- Migrating off Trello, Todoist, Microsoft To Do or TickTick with the built-in importers.

## Dependencies for

Vikunja itself is the only service; it needs no external database, cache or queue. Optional SMTP (reminder/reset mail) and OpenID Connect login can be enabled with upstream variables, and CalDAV clients connect directly to this service.

### Deployment Dependencies

| Variable | Value | Notes |
| --- | --- | --- |
| `ADMIN_PASSWORD` | generated at deploy | Password for the seeded `admin` account. Change it (and the email) in Settings after first login. |
| `VIKUNJA_SERVICE_SECRET` | generated at deploy | Session/JWT signing secret; keep it stable. |
| `VIKUNJA_SERVICE_ENABLEREGISTRATION` | `false` baked | Set `true` to open public sign-up. |
| `VIKUNJA_SERVICE_TIMEZONE` / `TZ` | `GMT` / `UTC` | Instance and container timezones, e.g. `America/Vancouver`. |
| `VIKUNJA_MAILER_*` | off | Optional SMTP for reminders and password resets. |
| `VIKUNJA_AUTH_OPENID_*` | off | Optional OpenID Connect login, per upstream docs. |

Port and public URL are derived at boot from the Railway environment and never need setting by hand. Upstream: [go-vikunja/vikunja](https://github.com/go-vikunja/vikunja) v2.8.0, AGPL-3.0; screenshot from the upstream project site.
