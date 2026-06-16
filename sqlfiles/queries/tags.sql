-- name: GetTag :one
SELECT * FROM tags
WHERE id = ? LIMIT 1;

-- name: GetTagByName :one
SELECT * FROM tags
WHERE tag = ? LIMIT 1;

-- name: ListTags :many
SELECT * FROM tags
ORDER BY tag;

-- name: CreateTag :one
INSERT INTO tags (tag)
VALUES (?)
RETURNING *;

-- name: UpdateTag :one
UPDATE tags
SET tag = ?
WHERE id = ?
RETURNING *;

-- name: DeleteTag :exec
DELETE FROM tags
WHERE id = ?;
