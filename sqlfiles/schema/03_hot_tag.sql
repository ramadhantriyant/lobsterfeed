-- 03_hot_tag.sql

-- +goose Up

-- +goose StatementBegin
CREATE TABLE hot_tag (
    id INTEGER PRIMARY KEY,
    tag_id INTEGER NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
    hottest_id TEXT NOT NULL REFERENCES hottest(id) ON DELETE CASCADE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
-- +goose StatementEnd

-- +goose StatementBegin
CREATE UNIQUE INDEX idx_hot_tag_tag_hottest ON hot_tag (tag_id, hottest_id);
-- +goose StatementEnd

-- +goose StatementBegin
CREATE TRIGGER trg_hot_tag_updated_at AFTER UPDATE ON hot_tag
BEGIN
    UPDATE hot_tag SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;
-- +goose StatementEnd

-- +goose Down

-- +goose StatementBegin
DROP TRIGGER IF EXISTS trg_hot_tag_updated_at;
-- +goose StatementEnd

-- +goose StatementBegin
DROP INDEX IF EXISTS idx_hot_tag_tag_hottest;
-- +goose StatementEnd

-- +goose StatementBegin
DROP TABLE IF EXISTS hot_tag;
-- +goose StatementEnd