package main

import (
	"context"
	"encoding/json"
	"io"
	"net/http"
	"time"

	"github.com/ramadhantriyant/lobsterfeed/internal/store"
)

type hotLobster struct {
	ShortID string   `json:"short_id"`
	Title   string   `json:"title"`
	URL     string   `json:"url"`
	Tags    []string `json:"tags"`
}

func main() {
	client := &http.Client{
		Timeout: 10 * time.Second,
	}

	req, err := http.NewRequest(http.MethodGet, "https://lobste.rs/hottest.json", nil)
	if err != nil {
		panic(err)
	}

	res, err := client.Do(req)
	if err != nil {
		panic(err)
	}
	defer res.Body.Close()

	body, err := io.ReadAll(res.Body)
	if err != nil {
		panic(err)
	}

	var lobsters []hotLobster
	if err := json.Unmarshal(body, &lobsters); err != nil {
		panic(err)
	}

	db, err := createDatabase()
	if err != nil {
		panic(err)
	}
	if err := runMigration(db); err != nil {
		panic(err)
	}

	q := store.New(db)

	ctx := context.Background()
	for _, lobster := range lobsters {
		param := store.CreateHottestParams{
			ID:    lobster.ShortID,
			Title: lobster.Title,
			Url:   lobster.URL,
		}
		if err := q.CreateHottest(ctx, param); err != nil {
			panic(err)
		}

		for _, tag := range lobster.Tags {
			t, err := q.GetTagByName(ctx, tag)
			if err != nil {
				t, err = q.CreateTag(ctx, tag)
				if err != nil {
					continue
				}
			}

			if err := q.CreateHotTag(ctx, store.CreateHotTagParams{
				TagID:     t.ID,
				HottestID: param.ID,
			}); err != nil {
				continue
			}
		}
	}
}
