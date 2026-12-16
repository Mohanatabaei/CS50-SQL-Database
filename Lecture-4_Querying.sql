/*
CS50 SQL — Lecture 4: Viewing
*/

/* ============================================================
   1. SIMPLIFYING — longlist.db
   ============================================================ */

/* Nested query: books by Fernanda Melchor. */

SELECT "title" FROM "books"
WHERE "id" IN (
    SELECT "book_id" FROM "authored"
    WHERE "author_id" = (
        SELECT "id" FROM "authors"
        WHERE "name" = 'Fernanda Melchor'
    )
);

/* Join authors, authored, and books. */

SELECT "name", "title" FROM "authors"
JOIN "authored" ON "authors"."id" = "authored"."author_id"
JOIN "books" ON "books"."id" = "authored"."book_id";

/* Save the joined result as a view. */

CREATE VIEW "longlist" AS
SELECT "name", "title" FROM "authors"
JOIN "authored" ON "authors"."id" = "authored"."author_id"
JOIN "books" ON "books"."id" = "authored"."book_id";

/* Query the view. */

SELECT * FROM "longlist";

SELECT "title" FROM "longlist"
WHERE "name" = 'Fernanda Melchor';

/* Order the results from the view by book title. */

SELECT "name", "title"
FROM "longlist"
ORDER BY "title";


/* ============================================================
   2. AGGREGATING — longlist.db
   ============================================================ */

/* Average rating for every book. */

SELECT "book_id", ROUND(AVG("rating"), 2) AS "rating"
FROM "ratings"
GROUP BY "book_id";

/* Join ratings with books to include title and year. */

SELECT "book_id", "title", "year",
       ROUND(AVG("rating"), 2) AS "rating"
FROM "ratings"
JOIN "books" ON "ratings"."book_id" = "books"."id"
GROUP BY "book_id";

/* Save the aggregate as a view. */

CREATE VIEW "average_book_ratings" AS
SELECT "book_id" AS "id", "title", "year",
       ROUND(AVG("rating"), 2) AS "rating"
FROM "ratings"
JOIN "books" ON "ratings"."book_id" = "books"."id"
GROUP BY "book_id";

/* Query the view. */

SELECT * FROM "average_book_ratings";

/* Average rating by year. */

SELECT "year", ROUND(AVG("rating"), 2) AS "rating"
FROM "average_book_ratings"
GROUP BY "year";

/* Temporary view: average ratings by year. */

CREATE TEMPORARY VIEW "average_ratings_by_year" AS
SELECT "year", ROUND(AVG("rating"), 2) AS "rating"
FROM "average_book_ratings"
GROUP BY "year";


/* ============================================================
   3. COMMON TABLE EXPRESSION (CTE) — longlist.db
   ============================================================ */

/* Drop the view before reusing its name in the CTE example. */

DROP VIEW "average_book_ratings";

/* CTE: average ratings by book, then average ratings by year. */

WITH "average_book_ratings" AS (
    SELECT "book_id", "title", "year",
           ROUND(AVG("rating"), 2) AS "rating"
    FROM "ratings"
    JOIN "books" ON "ratings"."book_id" = "books"."id"
    GROUP BY "book_id"
)
SELECT "year", ROUND(AVG("rating"), 2) AS "rating"
FROM "average_book_ratings"
GROUP BY "year";


/* ============================================================
   4. PARTITIONING — longlist.db
   ============================================================ */

/* View of books longlisted in 2022. */

CREATE VIEW "2022" AS
SELECT "id", "title" FROM "books"
WHERE "year" = 2022;

/* Query the 2022 view. */

SELECT * FROM "2022";


/* ============================================================
   5. SECURING — rideshare.db
   ============================================================ */

/* Create a view that hides rider names and anonymizes the rider. */

CREATE VIEW "analysis" AS
SELECT "id", "origin", "destination", 'Anonymous' AS "rider"
FROM "rides";

/* Query the secured view. */

SELECT * FROM "analysis";


/* ============================================================
   6. SOFT DELETIONS — mfa.db
   ============================================================ */

/* Add a deleted column; 0 means not deleted. */

ALTER TABLE "collections"
ADD COLUMN "deleted" INTEGER DEFAULT 0;

/* Mark Farmers working at dawn as deleted. */

UPDATE "collections"
SET "deleted" = 1
WHERE "title" = 'Farmers working at dawn';

/* View containing only rows that have not been deleted. */

CREATE VIEW "current_collections" AS
SELECT "id", "title", "accession_number", "acquired"
FROM "collections"
WHERE "deleted" = 0;

/* Query current collections. */

SELECT * FROM "current_collections";


/* ============================================================
   7. TRIGGERS WITH VIEWS — mfa.db
   ============================================================ */

/* INSTEAD OF DELETE: soft-delete the underlying collection row. */

CREATE TRIGGER "delete"
INSTEAD OF DELETE ON "current_collections"
FOR EACH ROW
BEGIN
    UPDATE "collections" SET "deleted" = 1
    WHERE "id" = OLD."id";
END;

/* Delete from the view; the trigger updates the underlying table. */

DELETE FROM "current_collections"
WHERE "title" = 'Imaginative landscape';

/* Verify the view after deletion. */

SELECT * FROM "current_collections";


/* INSTEAD OF INSERT: restore a previously soft-deleted row. */

CREATE TRIGGER "insert_when_exists"
INSTEAD OF INSERT ON "current_collections"
FOR EACH ROW
WHEN NEW."accession_number" IN (
    SELECT "accession_number" FROM "collections"
)
BEGIN
    UPDATE "collections"
    SET "deleted" = 0
    WHERE "accession_number" = NEW."accession_number";
END;


/* INSTEAD OF INSERT: insert a new row that does not exist yet. */

CREATE TRIGGER "insert_when_new"
INSTEAD OF INSERT ON "current_collections"
FOR EACH ROW
WHEN NEW."accession_number" NOT IN (
    SELECT "accession_number" FROM "collections"
)
BEGIN
    INSERT INTO "collections" ("title", "accession_number", "acquired")
    VALUES (NEW."title", NEW."accession_number", NEW."acquired");
END;


/* ============================================================
   SQLITE SHELL COMMANDS SHOWN IN THE LECTURE
   These are not SQL; run them at the SQLite prompt.
   ============================================================ */

/*
.schema
*/
