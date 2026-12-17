-- Full SQLite Schema exported from assets/englishkhmer.db
PRAGMA foreign_keys = ON;

CREATE TABLE "englishkhmer" (
	`id`	INTEGER NOT NULL,
	`englishword`	VARCHAR,
	`partofspeech`	TEXT,
	`englishphonetic`	VARCHAR,
	`khmerphonetic`	VARCHAR,
	`khmerdef`	TEXT,
	PRIMARY KEY(`id`,`englishword`)
);

CREATE TABLE favorites (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    word_id     INTEGER NOT NULL UNIQUE,
    created_at  TEXT    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (word_id)
        REFERENCES englishkhmer(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE history (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    word_id         INTEGER NOT NULL,
    searched_query  TEXT,
    viewed_at       TEXT    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (word_id)
        REFERENCES englishkhmer(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

CREATE TABLE app_settings (
    key         TEXT PRIMARY KEY,
    value       TEXT NOT NULL,
    updated_at  TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE UNIQUE INDEX idx_englishkhmer_id
    ON englishkhmer(id);

CREATE INDEX idx_englishkhmer_word
    ON englishkhmer(englishword);

CREATE INDEX idx_history_viewed_at
    ON history(viewed_at DESC);
