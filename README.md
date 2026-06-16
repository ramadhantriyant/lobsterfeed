# lobsterfeed

Fetches the [Lobsters](https://lobste.rs) hottest stories from
`https://lobste.rs/hottest.json` and stores them — along with their tags — in a
local SQLite database.

## How it works

1. Opens (and creates, if needed) a SQLite database at `lobsterfeed.db`.
2. Runs embedded [goose](https://github.com/pressly/goose) migrations to set up
   the schema.
3. Fetches the hottest feed and, for each story, upserts the story and links it
   to its tags.

Re-running is idempotent: stories (`hottest`) and story/tag links (`hot_tag`)
use `ON CONFLICT DO NOTHING`, and tags are looked up before being created, so
nothing is duplicated.

## Requirements

- Go 1.26+
- No CGO required — uses the pure-Go [`modernc.org/sqlite`](https://pkg.go.dev/modernc.org/sqlite) driver.

## Usage

```sh
go run ./cmd/client
```

This writes to `lobsterfeed.db` in the current directory. The file is
gitignored; delete it to start from a clean database.

Inspect the results with any SQLite client, e.g.:

```sh
sqlite3 lobsterfeed.db "SELECT title, url FROM hottest ORDER BY created_at DESC;"
```

## Schema

| Table     | Description                                            |
| --------- | ------------------------------------------------------ |
| `hottest` | A hottest story (`id` is the Lobsters short id).       |
| `tags`    | A tag name.                                            |
| `hot_tag` | Join table linking a story to a tag (unique per pair). |

## Project layout

```
cmd/client/          Entry point: fetch the feed and populate the database
internal/store/      sqlc-generated type-safe query code (do not edit)
sqlfiles/schema/     goose migrations (embedded into the binary)
sqlfiles/queries/    SQL queries that sqlc compiles into Go
sqlc.yaml            sqlc configuration
```

## Development

Queries and schema are managed with [sqlc](https://sqlc.dev). After editing
anything under `sqlfiles/`, regenerate the Go code:

```sh
sqlc generate
```
