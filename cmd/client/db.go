package main

import (
	"database/sql"
	"fmt"

	"github.com/pressly/goose/v3"
	"github.com/ramadhantriyant/lobsterfeed/sqlfiles"
	_ "modernc.org/sqlite"
)

func createDatabase() (*sql.DB, error) {
	db, err := sql.Open("sqlite", "lobsterfeed.db")
	if err != nil {
		return nil, err
	}

	db.SetMaxIdleConns(1)
	db.SetMaxOpenConns(1)

	if err := db.Ping(); err != nil {
		return nil, err
	}

	return db, nil
}

func runMigration(db *sql.DB) error {
	goose.SetLogger(goose.NopLogger())
	goose.SetBaseFS(sqlfiles.Migrations)
	if err := goose.SetDialect("sqlite3"); err != nil {
		return fmt.Errorf("set goose dialect: %w", err)
	}

	if err := goose.Up(db, "schema"); err != nil {
		return fmt.Errorf("run migrations: %w", err)
	}

	return nil
}
