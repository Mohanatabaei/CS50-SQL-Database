/*
CS50 SQL — Lecture 5: Optimizing
*/

/* ============================================================
   1. INDEXES — movies.db
   Official source: indexes/where.sql
   ============================================================ */

/* SQLite shell command: .schema */

SELECT * FROM "movies" LIMIT 5;

SELECT * FROM "movies"
WHERE "title" = 'Cars';

/* SQLite shell commands used to measure query time:
   .timer on
   .timer off
*/

SELECT * FROM "movies"
WHERE "title" = 'Cars';

CREATE INDEX "title_index" ON "movies" ("title");

SELECT * FROM "movies"
WHERE "title" = 'Cars';

EXPLAIN QUERY PLAN
SELECT * FROM "movies"
WHERE "title" = 'Cars';

DROP INDEX "title_index";

EXPLAIN QUERY PLAN
SELECT * FROM "movies"
WHERE "title" = 'Cars';


/* ============================================================
   2. INDEX ACROSS MULTIPLE TABLES
   Official source: indexes/nested.sql
   ============================================================ */

SELECT "title" FROM "movies" WHERE "id" IN (
    SELECT "movie_id" FROM "stars" WHERE "person_id" = (
        SELECT "id" FROM "people" WHERE "name" = 'Tom Hanks'
    )
);

EXPLAIN QUERY PLAN
SELECT "title" FROM "movies" WHERE "id" IN (
    SELECT "movie_id" FROM "stars" WHERE "person_id" = (
        SELECT "id" FROM "people" WHERE "name" = 'Tom Hanks'
    )
);

CREATE INDEX "person_index" ON "stars" ("person_id");

CREATE INDEX "name_index" ON "people" ("name");

EXPLAIN QUERY PLAN
SELECT "title" FROM "movies" WHERE "id" IN (
    SELECT "movie_id" FROM "stars" WHERE "person_id" = (
        SELECT "id" FROM "people" WHERE "name" = 'Tom Hanks'
    )
);

/* The lecture notes explicitly drop the old index before replacing it
   with a covering index. */

DROP INDEX "person_index";

CREATE INDEX "person_index" ON "stars" ("person_id", "movie_id");

EXPLAIN QUERY PLAN
SELECT "title" FROM "movies" WHERE "id" IN (
    SELECT "movie_id" FROM "stars" WHERE "person_id" = (
        SELECT "id" FROM "people" WHERE "name" = 'Tom Hanks'
    )
);

SELECT "title" FROM "movies" WHERE "id" IN (
    SELECT "movie_id" FROM "stars" WHERE "person_id" IN (
        SELECT "id" FROM "people" WHERE "name" = 'Tom Hanks'
    )
);


/* ============================================================
   3. PARTIAL INDEXES — movies.db
   Official source: indexes/partial.sql
   ============================================================ */

SELECT "title" FROM "movies"
WHERE "year" = 2023;

CREATE INDEX "recents" ON "movies" ("title")
WHERE "year" = 2023;

SELECT "title" FROM "movies"
WHERE "year" = 2023;

EXPLAIN QUERY PLAN
SELECT "title" FROM "movies"
WHERE "year" = 2023;

EXPLAIN QUERY PLAN
SELECT "title" FROM "movies"
WHERE "year" = 1998;


/* ============================================================
   4. VACUUM — movies.db
   Official source: indexes/vacuum.sql
   ============================================================ */

/* Terminal command used in the lecture to inspect file size:
   du -b movies.db
*/

DROP INDEX IF EXISTS "title_index";

DROP INDEX IF EXISTS "people_index";

DROP INDEX IF EXISTS "name_index";

VACUUM;


/* ============================================================
   5. TRANSACTIONS — bank.db
   Official source: concurrency/transactions.sql
   ============================================================ */

/* SQLite shell command: .schema */

SELECT * FROM "accounts";

/* Updating balances without a transaction. */

UPDATE "accounts"
SET "balance" = "balance" + 10
WHERE "id" = 2;

SELECT * FROM "accounts";

UPDATE "accounts"
SET "balance" = "balance" - 10
WHERE "id" = 1;

SELECT * FROM "accounts";

/* Resetting the table to its previous balances. */

UPDATE "accounts"
SET "balance" = "balance" - 10
WHERE "id" = 2;

UPDATE "accounts"
SET "balance" = "balance" + 10
WHERE "id" = 1;

/* A successful transaction. */

BEGIN TRANSACTION;

UPDATE "accounts"
SET "balance" = "balance" + 10
WHERE "id" = 2;

UPDATE "accounts"
SET "balance" = "balance" - 10
WHERE "id" = 1;

COMMIT;

/* Demonstrating an invalid balance update without a transaction.
   The second UPDATE invokes the CHECK constraint error. */

UPDATE "accounts"
SET "balance" = "balance" + 10
WHERE "id" = 2;

UPDATE "accounts"
SET "balance" = "balance" - 10
WHERE "id" = 1;

/* Reverting the first update, then demonstrating ROLLBACK. */

UPDATE "accounts"
SET "balance" = "balance" - 10
WHERE "id" = 2;

BEGIN TRANSACTION;

UPDATE "accounts"
SET "balance" = "balance" + 10
WHERE "id" = 2;

UPDATE "accounts"
SET "balance" = "balance" - 10
WHERE "id" = 1;

ROLLBACK;


/* ============================================================
   6. RACE CONDITIONS — bank.db
   Official source: concurrency/race_conditions.sql

   These statements are intended to be run from separate SQLite
   connections (Connection 1, Connection 2, and Connection 3).
   Running them consecutively in one connection does not reproduce
   the race condition demonstrated in the lecture.
   ============================================================ */

/* Connection 1 */

SELECT "balance" FROM "accounts"
WHERE "id" = 3;

/* Connection 2 */

SELECT "balance" FROM "accounts"
WHERE "id" = 3;

/* Connection 1 */

UPDATE "accounts"
SET "balance" = "balance" + 30
WHERE "id" = 1;

/* Connection 2 */

UPDATE "accounts"
SET "balance" = "balance" + 30
WHERE "id" = 1;

/* Connection 3 */

SELECT "balance" FROM "accounts"
WHERE "id" = 1;

UPDATE "accounts"
SET "balance" = "balance" - 30
WHERE "id" = 1;

/* Connection 1 */

UPDATE "accounts"
SET "balance" = "balance" - 30
WHERE "id" = 3;

/* Connection 2 */

UPDATE "accounts"
SET "balance" = "balance" - 30
WHERE "id" = 3;


/* ============================================================
   7. LOCKS — bank.db
   ============================================================ */

/* Begins an exclusive transaction and locks the database. */

BEGIN EXCLUSIVE TRANSACTION;
