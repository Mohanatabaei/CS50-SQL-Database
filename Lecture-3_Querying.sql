/*
CS50 SQL — Lecture 3: Writing
*/

/* ============================================================
   1. DATABASE SCHEMA — collections
   Database: mfa.db
   ============================================================ */

CREATE TABLE "collections" (
    "id" INTEGER,
    "title" TEXT NOT NULL,
    "accession_number" TEXT NOT NULL UNIQUE,
    "acquired" NUMERIC,
    PRIMARY KEY("id")
);

SELECT * FROM "collections";


/* ============================================================
   2. INSERTING INDIVIDUAL ROWS
   ============================================================ */

INSERT INTO "collections" ("id", "title", "accession_number", "acquired")
VALUES (1, 'Profusion of flowers', '56.257', '1956-04-12');

INSERT INTO "collections" ("id", "title", "accession_number", "acquired")
VALUES (2, 'Farmers working at dawn', '11.6152', '1911-08-03');

INSERT INTO "collections" ("title", "accession_number", "acquired")
VALUES ('Spring outing', '14.76', '1914-01-08');

SELECT * FROM "collections";

/* The following two INSERT statements intentionally violate constraints. */

INSERT INTO "collections" ("title", "accession_number", "acquired")
VALUES ('Spring outing', '14.76', '1914-01-08');

INSERT INTO "collections" ("title", "accession_number", "acquired")
VALUES (NULL, '56.496', '1914-01-08');


/* ============================================================
   3. INSERTING MULTIPLE ROWS
   ============================================================ */

INSERT INTO "collections" ("title", "accession_number", "acquired")
VALUES
('Imaginative landscape', '56.496', NULL),
('Peonies and butterfly', '06.1899', '1906-01-01');

SELECT * FROM "collections";


/* ============================================================
   4. IMPORTING CSV — CSV with ID column
   SQLite shell command: run inside the SQLite prompt.
   ============================================================ */

.import --csv --skip 1 mfa.csv collections

SELECT * FROM "collections";


/* ============================================================
   5. IMPORTING CSV — CSV without ID column
   This stage starts with a fresh/recreated mfa.db and schema.
   ============================================================ */

DELETE FROM "collections";

.import --csv mfa.csv temp

SELECT * FROM "temp";

INSERT INTO "collections" ("title", "accession_number", "acquired")
SELECT "title", "accession_number", "acquired" FROM "temp";

DROP TABLE "temp";

SELECT * FROM "collections";


/* ============================================================
   6. DELETING DATA — collections
   ============================================================ */

DELETE FROM "collections";

DELETE FROM "collections"
WHERE "title" = 'Spring outing';

DELETE FROM "collections"
WHERE "acquired" IS NULL;

SELECT * FROM "collections";

DELETE FROM "collections"
WHERE "acquired" < '1909-01-01';


/* ============================================================
   7. FOREIGN KEY CONSTRAINTS — artists, collections, created
   This section uses the MFA database with the related tables.
   ============================================================ */

DROP TABLE IF EXISTS "created";
DROP TABLE IF EXISTS "artists";

/* The related tables and sample data used for the foreign-key examples. */

CREATE TABLE "artists" (
    "id" INTEGER,
    "name" TEXT NOT NULL,
    PRIMARY KEY("id")
);

INSERT INTO "artists" ("name")
VALUES
('Li Yin'),
('Qian Weicheng'),
('Unidentified artist'),
('Zhou Chen');

CREATE TABLE "created" (
    "artist_id" INTEGER,
    "collection_id" INTEGER,
    PRIMARY KEY("artist_id", "collection_id"),
    FOREIGN KEY("artist_id") REFERENCES "artists"("id"),
    FOREIGN KEY("collection_id") REFERENCES "collections"("id")
);

INSERT INTO "created" ("artist_id", "collection_id")
VALUES
((SELECT "id" FROM "artists" WHERE "name" = 'Li Yin'),
 (SELECT "id" FROM "collections" WHERE "title" = 'Imaginative landscape')),
((SELECT "id" FROM "artists" WHERE "name" = 'Qian Weicheng'),
 (SELECT "id" FROM "collections" WHERE "title" = 'Profusion of flowers')),
((SELECT "id" FROM "artists" WHERE "name" = 'Unidentified artist'),
 (SELECT "id" FROM "collections" WHERE "title" = 'Farmers working at dawn')),
((SELECT "id" FROM "artists" WHERE "name" = 'Zhou Chen'),
 (SELECT "id" FROM "collections" WHERE "title" = 'Spring outing'));

/* Demonstrates a foreign-key constraint error. */

DELETE FROM "artists"
WHERE "name" = 'Unidentified artist';

/* Deletes the artist's affiliation using a hard-coded ID. */

DELETE FROM "created"
WHERE "artist_id" = 3;

/* Deletes the artist's affiliation using a subquery. */

DELETE FROM "created"
WHERE "artist_id" = (
    SELECT "id"
    FROM "artists"
    WHERE "name" = 'Unidentified artist'
);

/* Deletes the artist after deleting the affiliation. */

DELETE FROM "artists"
WHERE "name" = 'Unidentified artist';


/* ============================================================
   8. FOREIGN KEY ON DELETE CASCADE
   Recreate the relationship with ON DELETE CASCADE enabled.
   ============================================================ */

DROP TABLE IF EXISTS "created";

CREATE TABLE "created" (
    "artist_id" INTEGER,
    "collection_id" INTEGER,
    PRIMARY KEY("artist_id", "collection_id"),
    FOREIGN KEY("artist_id") REFERENCES "artists"("id") ON DELETE CASCADE,
    FOREIGN KEY("collection_id") REFERENCES "collections"("id") ON DELETE CASCADE
);

INSERT INTO "created" ("artist_id", "collection_id")
VALUES
((SELECT "id" FROM "artists" WHERE "name" = 'Li Yin'),
 (SELECT "id" FROM "collections" WHERE "title" = 'Imaginative landscape')),
((SELECT "id" FROM "artists" WHERE "name" = 'Qian Weicheng'),
 (SELECT "id" FROM "collections" WHERE "title" = 'Profusion of flowers')),
((SELECT "id" FROM "artists" WHERE "name" = 'Unidentified artist'),
 (SELECT "id" FROM "collections" WHERE "title" = 'Farmers working at dawn')),
((SELECT "id" FROM "artists" WHERE "name" = 'Zhou Chen'),
 (SELECT "id" FROM "collections" WHERE "title" = 'Spring outing'));

DELETE FROM "artists"
WHERE "name" = 'Unidentified artist';

SELECT * FROM "created";


/* ============================================================
   9. UPDATING DATA — authorship
   Database: mfa.db
   ============================================================ */

/* Demonstrates an UPDATE without a WHERE condition. */

UPDATE "created"
SET "artist_id" = (
    SELECT "id"
    FROM "artists"
    WHERE "name" = 'Li Yin'
);

/* Correctly updates the authorship of one specific collection. */

UPDATE "created"
SET "artist_id" = (
    SELECT "id"
    FROM "artists"
    WHERE "name" = 'Li Yin'
)
WHERE "collection_id" = (
    SELECT "id"
    FROM "collections"
    WHERE "title" = 'Farmers working at dawn'
);


/* ============================================================
   10. CLEANING DATA — votes
   Database: votes.db
   File: votes.csv
   ============================================================ */

.import votes.csv votes

SELECT "title", COUNT("title")
FROM "votes"
GROUP BY "title";

UPDATE "votes"
SET "title" = trim("title");

UPDATE "votes"
SET "title" = upper("title");

UPDATE "votes"
SET "title" = 'FARMERS WORKING AT DAWN'
WHERE "title" = 'FARMERS WORKING';

UPDATE "votes"
SET "title" = 'FARMERS WORKING AT DAWN'
WHERE "title" = 'FAMERS WORKING AT DAWN';

UPDATE "votes"
SET "title" = 'FARMERS WORKING AT DAWN'
WHERE "title" LIKE 'Fa%';

UPDATE "votes"
SET "title" = 'IMAGINATIVE LANDSCAPE'
WHERE "title" LIKE 'Imag%';

UPDATE "votes"
SET "title" = 'PROFUSION OF FLOWERS'
WHERE "title" LIKE 'Profusion %';


/* ============================================================
   11. TRIGGERS — transactions
   Database: mfa.db
   ============================================================ */

CREATE TABLE "transactions" (
    "id" INTEGER,
    "title" TEXT,
    "action" TEXT,
    PRIMARY KEY("id")
);

CREATE TRIGGER "sell"
BEFORE DELETE ON "collections"
BEGIN
    INSERT INTO "transactions" ("title", "action")
    VALUES (OLD."title", 'sold');
END;

.schema

DELETE FROM "collections"
WHERE "title" = 'Profusion of flowers';

CREATE TRIGGER "buy"
AFTER INSERT ON "collections"
BEGIN
    INSERT INTO "transactions" ("title", "action")
    VALUES (NEW."title", 'bought');
END;

INSERT INTO "collections" ("title", "accession_number", "acquired")
VALUES ('Profusion of flowers', '56.257', '1956-04-12');


/* ============================================================
   12. SOFT DELETIONS
   Database: mfa.db
   ============================================================ */

ALTER TABLE "collections"
ADD COLUMN "deleted" INTEGER DEFAULT 0;

.schema "collections"

SELECT * FROM "collections";

UPDATE "collections"
SET "deleted" = 1
WHERE "title" = 'Farmers working at dawn';

SELECT * FROM "collections"
WHERE "deleted" != 1;
