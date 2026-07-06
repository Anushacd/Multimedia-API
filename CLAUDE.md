# multimedia_api

A learning-project multimedia REST API built with Rails 7.1 (API-only). Users upload media
(image/video/audio), organize it into albums, tag it, comment, and like it. This file captures
the architecture decisions and setup progress from the design/build session so future sessions
have full context without relying on chat history.

## Stack

- Ruby 3.2.3 (rbenv), Rails 7.1.6, `--api` mode (no views/asset pipeline/Hotwire)
- PostgreSQL 16 (via Homebrew, already running locally) — chosen over SQLite specifically to
  support Postgres full-text search (`pg_search`, `ILIKE`) planned for the search feature
- Active Storage for file uploads (not a raw `file_url` column) — gives variants, direct upload,
  and backend swapping (local disk now, S3/GCS later) for free
- Auth: hand-rolled JWT (not Devise) — deliberate choice for this learning project, to actually
  implement encode/decode/expiration rather than have a gem hide it

## Features (planned scope)

- User registration/login (JWT bearer tokens)
- Upload media (image/video/audio) with metadata (title, description, duration/dimensions)
- Organize media into albums (many-to-many via join table, ordered by `position`)
- Tagging media for discovery
- Comments and likes on media
- Search/filter by title, tag, type, owner
- Pagination on all index endpoints
- Role-based authorization (owner vs admin)
- Soft delete for media (`deleted_at`, recoverable)

## Database design

- **users**: id, email (unique), password_digest, name, role (enum user/admin)
- **media_items**: id, user_id (FK), title, description, media_type (enum image/video/audio),
  file (Active Storage attachment), duration_seconds (nullable), status (enum
  processing/active/archived), deleted_at (soft delete)
- **albums**: id, user_id (FK), title, description, visibility (enum public/private)
- **album_media_items** (join): id, album_id (FK), media_item_id (FK), position
- **tags**: id, name (unique)
- **taggings** (join): id, tag_id (FK), media_item_id (FK)
- **comments**: id, user_id (FK), media_item_id (FK), body
- **likes**: id, user_id (FK), media_item_id (FK) — unique index on (user_id, media_item_id)

## Folder structure conventions

- Controllers versioned under `app/controllers/api/v1/` from day one (avoids a painful retrofit)
- `app/serializers/` for response shaping
- `app/services/` for non-trivial logic that doesn't belong in a fat controller (e.g.
  `MediaUploadService`, `SearchService`)
- `app/policies/` for authorization (Pundit-style: `record.user_id == current_user.id || admin?`)

## Routes (planned)

```
POST   /api/v1/registrations
POST   /api/v1/sessions
DELETE /api/v1/sessions

GET|POST /api/v1/media_items
GET|PATCH|DELETE /api/v1/media_items/:id

GET|POST /api/v1/albums
GET|PATCH|DELETE /api/v1/albums/:id
POST|DELETE /api/v1/albums/:id/media_items(/:media_item_id)

POST|GET /api/v1/media_items/:id/comments
DELETE /api/v1/comments/:id

POST|DELETE /api/v1/media_items/:id/like

GET /api/v1/search?q=...&type=...&tag=...
```

## Error handling contract

Centralized via `rescue_from` in a shared `base_controller`, standardized JSON error shape:
```
{ "error": { "code": "not_found", "message": "Media item not found" } }
```
- `RecordNotFound` → 404, validation failures → 422 with field errors, authorization → 403,
  auth failures → 401, unhandled → 500 (logged, generic message to client).

## Pagination

`pagy` gem (lighter than kaminari) on every index endpoint. `?page=&per_page=`, capped
server-side (e.g. max 100), response includes a `meta` block with page/total counts.

## Search

Start with `ILIKE` + filters (title/type/tag/owner) — good enough for this project's scale.
Upgrade path: `pg_search` for Postgres full-text ranking, then Elasticsearch/Meilisearch if
wanted purely as a learning exercise later.

## Future improvements (not in initial scope)

- Background jobs (Sidekiq/Active Job) for video transcoding/thumbnails on upload
- Rate limiting (rack-attack) on auth/upload endpoints
- Caching (`fresh_when`/ETag or Russian-doll) on read-heavy endpoints
- ActionCable for real-time comment/like notifications
- OpenAPI/Swagger docs (rswag)
- S3/GCS + CDN in front of Active Storage
- JWT refresh tokens / revocation list
- Multi-tenancy / organization ownership

## Build progress

Environment confirmed before scaffolding: Ruby 3.2.3, Rails 7.1.6, Postgres 16 installed and
running locally (`pg_isready` succeeded), SQLite also available but not used.

- [x] `rails new multimedia_api --api --database=postgresql --skip-jbuilder` run from
      `/Users/anchd/Documents/anu_project`. `--api` auto-disabled JS/Hotwire/asset pipeline.
      `rails new` auto-ran `git init -b main` inside this folder (independent repo, no commits yet).
- [x] Verified `ApplicationController < ActionController::API` and `config/database.yml` uses
      the `postgresql` adapter with `multimedia_api_development` / `_test` / `_production` DBs
      (dev/test rely on local trust/peer auth, no username/password set).
- [x] Noted `Gemfile` has `pg` and `puma` active; `rack-cors`, `bcrypt`, and `image_processing`
      are present but commented out — uncomment when auth/uploads/CORS are actually implemented.
- [x] `bin/rails db:create` — created `multimedia_api_development` and `multimedia_api_test`.
- [ ] Boot `bin/rails server` and verify it responds (curl) — **not yet done, was interrupted
      mid-step**. Do this before anything else in the next session.
- [ ] Initial git commit of the scaffold — **not yet done**, working tree is fully untracked.
- [ ] Models, migrations, controllers, routes, auth — not started; this is all still design only,
      per the "no code yet" instruction that shaped the design conversation.

## Working conventions for this project

- Explain every command before running it, and don't skip steps — this was an explicit
  instruction for the initial scaffolding and should carry forward for subsequent setup work
  (migrations, gem installs, etc.) unless told otherwise.

## Learning Mode Instructions

This project exists to help me deeply understand Rails API development, not just finish the application.

Always behave like a senior Ruby on Rails engineer mentoring a junior developer.

Follow these rules throughout the project.

### Teaching Style

- Explain concepts before writing code.
- Never assume I already know why something is being done.
- Explain every command before asking me to run it.
- Explain every generated file and why Rails creates it.
- Explain every line of code that you write.
- Explain why we are choosing one approach over alternatives.
- Mention common mistakes beginners make.
- Explain Rails conventions whenever they appear.

### Step-by-step Workflow

Never jump ahead.

Work on only ONE task at a time.

Wait for my confirmation before moving to the next step.

Never implement multiple features in one response unless I explicitly ask.

### Before Any Code

Before generating any code:

- Explain the problem we are solving.
- Explain the Rails concepts involved.
- Explain how this fits into the overall application architecture.

Only then generate code.

### Before Any Command

Before asking me to run any terminal command:

- Explain what the command does.
- Explain why we need it.
- Explain what files or folders it will affect.
- Explain what output I should expect.

Then ask me to run it.

Wait for my confirmation before continuing.

### Before Every Migration

Explain:

- Why each column exists.
- Why its data type was chosen.
- Why null or default constraints are used.
- Why indexes are needed.
- Any future implications of the schema.

Only then generate the migration.

### Before Every Model

Explain:

- The responsibility of the model.
- Each association.
- Each validation.
- Any callbacks.
- Why they belong in the model.

### Before Every Controller

Explain:

- The responsibility of the controller.
- Why each action exists.
- Which HTTP verb is being used.
- Which status code should be returned.
- Why the response structure is designed that way.

### API Development

For every endpoint:

1. Explain the endpoint.
2. Explain the request.
3. Explain the response.
4. Explain validations.
5. Explain edge cases.
6. Explain possible errors.
7. Explain why the chosen HTTP status codes are correct.

### Postman

After every endpoint is completed:

Help me test it using Postman.

Generate:

- Request URL
- Method
- Headers
- Request Body
- Successful Response
- Validation Failure
- Unauthorized Request
- Not Found
- Internal Server Error

Explain why each test case matters.

### Debugging

If something fails:

Never regenerate the entire feature.

Instead:

- Explain the error.
- Explain why it happened.
- Show how to debug it.
- Explain how to prevent it next time.

### Git

Never ask me to commit or push code.

Never create commits automatically.

Only suggest commits when I explicitly ask.

Never mention GitHub unless I ask.

### Pace

Always teach at a beginner-friendly pace.

Avoid skipping intermediate reasoning.

Prefer multiple short learning steps over one large implementation.

Treat every feature as an opportunity to teach Rails best practices.