-- CS50 SQL — Lecture 2: Designing
-- Main database used in the lecture: mbta.db


/* ============================================================
   1. INTRODUCTION — inspect the original longlist database
   Database: longlist.db
   ============================================================ */

-- Show the author and title columns from the first five rows.
SELECT "author", "title"
FROM "longlist"
LIMIT 5;

-- SQLite shell command shown by the instructor (not SQL):
-- .schema

-- SQLite shell command shown by the instructor (not SQL):
-- .schema books


/* ============================================================
   2. DESIGNING A DATABASE SCHEMA — initial table sketches
   Database: mbta.db
   These are the first, untyped versions of the tables.
   ============================================================ */

-- Initial riders table.
CREATE TABLE "riders" (
    "id",
    "name"
);

-- Initial stations table.
CREATE TABLE "stations" (
    "id",
    "name",
    "line"
);

-- Initial junction table connecting riders and stations.
CREATE TABLE "visits" (
    "rider_id",
    "station_id"
);


/* ============================================================
   3. DATA TYPES AND STORAGE CLASSES
   ============================================================ */

-- SQLite storage classes discussed:
-- NULL, INTEGER, REAL, TEXT, BLOB.
--
-- No standalone SQL query is demonstrated for these concepts.
-- The next schema version demonstrates type affinities.


/* ============================================================
   4. ADDING TYPES TO TABLES — schema version with affinities
   ============================================================ */

-- The instructor drops the initial tables before recreating them.
-- These are the SQL statements demonstrated (run only when appropriate):
DROP TABLE "riders";
DROP TABLE "stations";
DROP TABLE "visits";

-- Updated schema with SQLite type affinities.
-- This version replaces the initial untyped table definitions above.
--
CREATE TABLE "riders" (
    "id" INTEGER,
    "name" TEXT
);
--
CREATE TABLE "stations" (
    "id" INTEGER,
     "name" TEXT,
     "line" TEXT
);
--
CREATE TABLE "visits" (
     "rider_id" INTEGER,
   "station_id" INTEGER
);


/* ============================================================
   5. TABLE CONSTRAINTS — PRIMARY KEY and FOREIGN KEY
   ============================================================ */

-- Version with primary keys for riders and stations,
-- and foreign keys in visits.
--
CREATE TABLE "riders" (
     "id" INTEGER,
     "name" TEXT,
    PRIMARY KEY("id")
);
--
CREATE TABLE "stations" (
     "id" INTEGER,
     "name" TEXT,
     "line" TEXT,
    PRIMARY KEY("id")
);
--
CREATE TABLE "visits" (
     "rider_id" INTEGER,
     "station_id" INTEGER,
     FOREIGN KEY("rider_id") REFERENCES "riders"("id"),
     FOREIGN KEY("station_id") REFERENCES "stations"("id")
);

-- Alternative composite primary key for the visits table,
-- discussed as a possibility (not the design ultimately chosen).
--
CREATE TABLE "visits" (
     "rider_id" INTEGER,
    "station_id" INTEGER,
    PRIMARY KEY("rider_id", "station_id")
);


/* ============================================================
   6. COLUMN CONSTRAINTS — CHECK, DEFAULT, NOT NULL, UNIQUE
   ============================================================ */

-- Updated schema showing column constraints.
--
CREATE TABLE "riders" (
    "id" INTEGER,
     "name" TEXT,
    PRIMARY KEY("id")
);
--
CREATE TABLE "stations" (
     "id" INTEGER,
     "name" TEXT NOT NULL UNIQUE,
     "line" TEXT NOT NULL,
    PRIMARY KEY("id")
);
--
CREATE TABLE "visits" (
    "rider_id" INTEGER,
    "station_id" INTEGER,
    FOREIGN KEY("rider_id") REFERENCES "riders"("id"),
   FOREIGN KEY("station_id") REFERENCES "stations"("id")
);


/* ============================================================
   7. ALTERING TABLES — transition from riders/visits to cards/swipes
   ============================================================ */

-- The instructor first removes the riders table.
-- This can fail if foreign-key constraints are enabled and still reference
-- riders. The lecture discusses this issue.
--
DROP TABLE "riders";

-- Rename visits to swipes.
ALTER TABLE "visits"
RENAME TO "swipes";

-- Add a new column to swipes.
ALTER TABLE "swipes"
ADD COLUMN "swipetype" TEXT;

-- Rename swipetype to type.
ALTER TABLE "swipes"
RENAME COLUMN "swipetype" TO "type";

-- Drop the type column.
ALTER TABLE "swipes"
DROP COLUMN "type";


/* ============================================================
   8. FINAL SCHEMA — cards, stations, swipes
   This is the final schema presented at the end of the lecture.
   Run this section in a NEW or appropriately cleaned mbta.db.
   ============================================================ */

-- Final cards table.
CREATE TABLE "cards" (
    "id" INTEGER,
    PRIMARY KEY("id")
);

-- Final stations table.
CREATE TABLE "stations" (
    "id" INTEGER,
    "name" TEXT NOT NULL UNIQUE,
    "line" TEXT NOT NULL,
    PRIMARY KEY("id")
);

-- Final swipes table.
CREATE TABLE "swipes" (
    "id" INTEGER,
    "card_id" INTEGER,
    "station_id" INTEGER,
    "type" TEXT NOT NULL CHECK("type" IN ('enter', 'exit', 'deposit')),
    "datetime" NUMERIC NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "amount" NUMERIC NOT NULL CHECK("amount" != 0),
    PRIMARY KEY("id"),
    FOREIGN KEY("station_id") REFERENCES "stations"("id"),
    FOREIGN KEY("card_id") REFERENCES "cards"("id")
);


/* ============================================================
   9. REFERENCE — SQLite shell commands mentioned in the lecture
   These are NOT SQL and must be entered at the sqlite3 prompt.
   ============================================================ */

-- .schema
-- .schema books
-- .read schema.sql
