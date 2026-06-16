-- name: GetHottest :one
SELECT * FROM hottest
WHERE id = ? LIMIT 1;

-- name: ListHottest :many
SELECT * FROM hottest
ORDER BY created_at DESC;

-- name: ListHottestPaginated :many
SELECT * FROM hottest
ORDER BY created_at DESC
LIMIT ? OFFSET ?;

-- name: CreateHottest :exec
INSERT INTO hottest (id, title, url)
VALUES (?, ?, ?)
ON CONFLICT(id) DO NOTHING;

-- name: UpsertHottest :one
INSERT INTO hottest (id, title, url)
VALUES (?, ?, ?)
ON CONFLICT(id) DO UPDATE SET
    title = excluded.title,
    url = excluded.url
RETURNING *;

-- name: UpdateHottest :one
UPDATE hottest
SET title = ?,
    url = ?
WHERE id = ?
RETURNING *;

-- name: DeleteHottest :exec
DELETE FROM hottest
WHERE id = ?;
