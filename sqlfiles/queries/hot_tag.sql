-- name: GetHotTag :one
SELECT * FROM hot_tag
WHERE id = ? LIMIT 1;

-- name: ListHotTags :many
SELECT * FROM hot_tag
ORDER BY created_at DESC;

-- name: ListTagsForHottest :many
SELECT t.* FROM tags t
JOIN hot_tag ht ON ht.tag_id = t.id
WHERE ht.hottest_id = ?
ORDER BY t.tag;

-- name: ListHottestForTag :many
SELECT h.* FROM hottest h
JOIN hot_tag ht ON ht.hottest_id = h.id
WHERE ht.tag_id = ?
ORDER BY h.created_at DESC;

-- name: CreateHotTag :exec
INSERT INTO hot_tag (tag_id, hottest_id)
VALUES (?, ?)
ON CONFLICT(tag_id, hottest_id) DO NOTHING;

-- name: DeleteHotTag :exec
DELETE FROM hot_tag
WHERE id = ?;

-- name: DeleteHotTagsForHottest :exec
DELETE FROM hot_tag
WHERE hottest_id = ?;
