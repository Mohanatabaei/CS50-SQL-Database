-- CS50 SQL - Lecture 0: Querying
-- Database: longlist.db
-- Table: longlist
/* ================================================================
   1. SELECT
   ================================================================ */

SELECT *
FROM "longlist";

SELECT "title"
FROM "longlist";

SELECT "title", "author"
FROM "longlist";

-- Demonstration: lowercase SQL keywords also work, but uppercase is clearer.
select title from longlist;


/* ================================================================
   2. LIMIT
   ================================================================ */

SELECT "title"
FROM "longlist"
LIMIT 10;

SELECT "title"
FROM "longlist"
LIMIT 5;


/* ================================================================
   3. WHERE and comparison operators
   ================================================================ */

SELECT "title", "author"
FROM "longlist"
WHERE "year" = 2023;

SELECT "title", "author"
FROM "longlist"
WHERE "year" = 2022;

SELECT "title", "author"
FROM "longlist"
WHERE "year" = 2021;

SELECT "title", "format"
FROM "longlist"
WHERE "format" != 'hardcover';

SELECT "title", "format"
FROM "longlist"
WHERE "format" <> 'hardcover';

SELECT "title", "format"
FROM "longlist"
WHERE NOT "format" = 'hardcover';


/* ================================================================
   4. AND, OR, and parentheses
   ================================================================ */

SELECT "title", "author"
FROM "longlist"
WHERE "year" = 2022 OR "year" = 2023;

SELECT "title", "format"
FROM "longlist"
WHERE ("year" = 2022 OR "year" = 2023)
  AND "format" != 'hardcover';


/* ================================================================
   5. NULL
   ================================================================ */

SELECT "title", "translator"
FROM "longlist"
WHERE "translator" IS NULL;

SELECT "title", "translator"
FROM "longlist"
WHERE "translator" IS NOT NULL;


/* ================================================================
   6. LIKE
   ================================================================ */

SELECT "title"
FROM "longlist"
WHERE "title" LIKE '%love%';

SELECT "title"
FROM "longlist"
WHERE "title" LIKE 'The%';

SELECT "title"
FROM "longlist"
WHERE "title" LIKE 'The %';

SELECT "title"
FROM "longlist"
WHERE "title" LIKE 'The%love%';

SELECT "title"
FROM "longlist"
WHERE "title" LIKE 'P_re';

-- The instructor first displays the titles to identify the title "Tyll".
SELECT "title"
FROM "longlist";

SELECT "title"
FROM "longlist"
WHERE "title" LIKE 'T___';

SELECT "title"
FROM "longlist"
WHERE "title" LIKE 'TY____';


/* ================================================================
   7. Range conditions
   ================================================================ */

SELECT "title", "year"
FROM "longlist"
WHERE "year" = 2019
   OR "year" = 2020
   OR "year" = 2021
   OR "year" = 2022;

SELECT "title", "year"
FROM "longlist"
WHERE "year" >= 2019
  AND "year" <= 2022;

SELECT "title", "year"
FROM "longlist"
WHERE "year" BETWEEN 2019 AND 2022;

SELECT "title", "rating"
FROM "longlist"
WHERE "rating" > 4.0;

SELECT "title", "rating", "votes"
FROM "longlist"
WHERE "rating" > 4.0
  AND "votes" > 10000;

SELECT "title", "pages"
FROM "longlist"
WHERE "pages" < 300;


/* ================================================================
   8. Case sensitivity with LIKE and =
   ================================================================ */

SELECT "title"
FROM "longlist"
WHERE "title" LIKE 'pyre';

SELECT "title"
FROM "longlist"
WHERE "title" = 'pyre';


/* ================================================================
   9. ORDER BY
   ================================================================ */

SELECT "title", "rating"
FROM "longlist"
ORDER BY "rating"
LIMIT 10;

SELECT "title", "rating"
FROM "longlist"
ORDER BY "rating" DESC
LIMIT 10;

-- First version: sort by rating and then by votes.
SELECT "title", "rating"
FROM "longlist"
ORDER BY "rating" DESC, "votes" DESC
LIMIT 10;

-- Revised version: also display the votes column.
SELECT "title", "rating", "votes"
FROM "longlist"
ORDER BY "rating" DESC, "votes" DESC
LIMIT 10;

SELECT "title", "rating"
FROM "longlist"
WHERE "rating" = 4.932;

SELECT "title"
FROM "longlist"
ORDER BY "title";

SELECT "title"
FROM "longlist"
ORDER BY "title" DESC;


/* ================================================================
   10. Aggregate functions
   ================================================================ */

SELECT AVG("rating")
FROM "longlist";

SELECT ROUND(AVG("rating"), 2)
FROM "longlist";

SELECT ROUND(AVG("rating"), 2) AS "average rating"
FROM "longlist";

SELECT MAX("rating")
FROM "longlist";

SELECT MIN("rating")
FROM "longlist";

SELECT "title", "votes"
FROM "longlist";

SELECT SUM("votes")
FROM "longlist";

SELECT COUNT(*)
FROM "longlist";

SELECT COUNT("translator")
FROM "longlist";

SELECT MAX("title"), MIN("title")
FROM "longlist";

-- Repeated in the lecture to compare the two counts.
SELECT COUNT(*)
FROM "longlist";

SELECT COUNT("translator")
FROM "longlist";

SELECT COUNT("publisher")
FROM "longlist";

SELECT "publisher"
FROM "longlist";

SELECT DISTINCT "publisher"
FROM "longlist";

SELECT COUNT(DISTINCT "publisher")
FROM "longlist";
