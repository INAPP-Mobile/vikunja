# Vikunja

[Vikunja](https://vikunja.io/) is the open-source to-do and project manager: organize tasks in projects with list, kanban, Gantt, table and calendar views, subtasks, labels, reminders, attachments, CalDAV sync and a full REST API — a self-hosted alternative to Todoist, Trello and Microsoft To Do. This template deploys the official Vikunja v2.8.0 binary (pinned by digest) as a single service with SQLite storage on a persistent volume, registration closed, and an admin account seeded at deploy time.

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/vikunja-1?utm_campaign=vikunja)

![Vikunja kanban view](assets/vikunja-screenshot.png)

*Screenshot: the Vikunja kanban view (upstream project image, [vikunja.io](https://vikunja.io/)).*

## Deploy and Host

One service, one volume:

- **App** — official `vikunja/vikunja` v2.8.0 binary, pinned by manifest-list digest. The upstream image is `scratch`-based with no shell, so the wrapper runs the same static binary on a pinned Alpine base and derives the listen interface from Railway's injected `PORT` and the public URL from the live Railway domain on every boot.
- **Storage** — SQLite database (`/data/vikunja.db`) and task attachments (`/data/files`) on the Railway volume mounted at `/data`. No separate database service to run or pay for.
- **First boot** — migrations run automatically and the `admin` account is seeded from the generated `ADMIN_PASSWORD`. Registration is closed by default, so a fresh deploy is never an open signup form.
- **Healthcheck** — `/health`, upstream's own unauthenticated health endpoint.
- **Privacy** — upstream's default Sentry error reporting is baked off; nothing phones home.

Sign in as **`admin`** with the generated `ADMIN_PASSWORD` from your service variables, then change the password and email in Settings. To let teammates register, set `VIKUNJA_SERVICE_ENABLEREGISTRATION=true` on the service (or invite them per project after they have an account).

## Why Deploy

- **Your tasks stay yours** — projects, attachments and history live on your own instance, not in a hosted tracker's analytics or a plan-gated export.
- **Every view, one app** — list, kanban board, Gantt chart, table and calendar over the same tasks, plus CalDAV so phone task apps sync natively.
- **One-click, no `:latest`** — the version is pinned by digest, the admin account and signing secret are generated per deploy, and the domain/port wiring is automatic; there is no default password to hunt down and no open registration window.
- **Lightweight** — a single static Go binary with SQLite; the smallest Railway plan is plenty.

## Common Use Cases

- A personal Todoist/TickTick replacement synced to phone and desktop over CalDAV and the REST API.
- Small-team project boards with kanban/Gantt views, labels, assignees and file attachments.
- Household and family task lists with shared projects and reminders.
- Migrating off Trello, Todoist, Microsoft To Do or TickTick with Vikunja's built-in importers.

## Configuration

The deploy form has exactly two generated fields. Everything else is baked into the image or derived at boot; set a variable on the service only to override a baked default. Any upstream `VIKUNJA_*` variable (see the [upstream config docs](https://vikunja.io/docs/config-options/)) can be set the same way.

| Variable | Value | Notes |
| --- | --- | --- |
| `ADMIN_PASSWORD` | generated `${{secret(16)}}` | Password for the seeded `admin` account (email `admin@example.com`). Change both in Settings after first login. |
| `VIKUNJA_SERVICE_SECRET` | generated `${{secret(48)}}` | Session/JWT signing secret. Keep it stable; changing it invalidates existing sessions. |
| `VIKUNJA_SERVICE_ENABLEREGISTRATION` | `false` (baked) | Set `true` to open public sign-up. Closed by default for a private instance. |
| `VIKUNJA_SERVICE_TIMEZONE` | `GMT` (upstream default) | Instance timezone for due dates and reminders, e.g. `America/Vancouver`. |
| `TZ` | `UTC` (baked) | Container timezone for logs. |
| `VIKUNJA_MAILER_ENABLED` + `VIKUNJA_MAILER_*` | `false` (upstream default) | Enable with host/port/username/password/from-email for reminder and password-reset mail. |
| `VIKUNJA_AUTH_OPENID_ENABLED` + `VIKUNJA_AUTH_OPENID_*` | `false` (upstream default) | Optional OpenID Connect login, per upstream docs. |
| `VIKUNJA_SENTRY_ENABLED` / `VIKUNJA_SENTRY_FRONTENDENABLED` | `false` (baked) | Upstream Sentry error reporting, off by default in this template. |
| `VIKUNJA_DATABASE_PATH` / `VIKUNJA_FILES_BASEPATH` | `/data/vikunja.db` / `/data/files` (baked) | SQLite database and attachments on the volume. Do not change without moving the volume. |

Derived at boot, never set by hand: `VIKUNJA_SERVICE_INTERFACE` (from Railway's `PORT`) and `VIKUNJA_SERVICE_PUBLICURL` (from the live Railway domain).

### Deployment Dependencies

- **Plan** — runs comfortably on Railway's smallest plan; a single Go binary with SQLite.
- **Persistence** — one volume at `/data`. Back it up before major upgrades; Vikunja also has a built-in data export.
- **Port** — serves on Railway's injected `PORT`; the public domain is attached by the template.
- **Upstream** — [go-vikunja/vikunja](https://github.com/go-vikunja/vikunja) v2.8.0, AGPL-3.0. Updates ship as new pinned digests in this repo.
