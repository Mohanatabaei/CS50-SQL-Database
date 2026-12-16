-- CS50 SQL - Lecture 1: Relating
-- It includes queries for TWO databases:
--   1. longlist.db   (books, authors, publishers, translators, ratings)
--   2. sea_lions.db  (sea_lions, migrations)
/* ============================================================
   PART 1 — longlist.db
   SUBQUERIES: publishers and books
   ============================================================ */

-- Find the id of Fitzcarraldo Editions.
-- (The lecture first uses this as a visual example.)
SELECT "id"
FROM "publishers"
WHERE "publisher" = 'Fitzcarraldo Editions';

-- Use the publisher id found above to get its book titles.
SELECT "title"
FROM "books"
WHERE "publisher_id" = 5;

-- Combine the two queries using a subquery.
SELECT "title"
FROM "books"
WHERE "publisher_id" = (
    SELECT "id"
    FROM "publishers"
    WHERE "publisher" = 'Fitzcarraldo Editions'
);


-- SUBQUERIES: MacLehose Press
-- First, find the id of MacLehose Press.
SELECT "id"
FROM "publishers"
WHERE "publisher" = 'MacLehose Press';

-- Use the id returned above (12) to find the book titles.
SELECT "title"
FROM "books"
WHERE "publisher_id" = 12;

-- Rewrite the previous two queries as one nested query.
SELECT "title"
FROM "books"
WHERE "publisher_id" = (
    SELECT "id"
    FROM "publishers"
    WHERE "publisher" = 'MacLehose Press'
);


/* ============================================================
   SUBQUERIES: ratings for In Memory of Memory
   ============================================================ */

-- Find the book id.
SELECT "id"
FROM "books"
WHERE "title" = 'In Memory of Memory';

-- Find the ratings for the book id returned above (33).
SELECT "rating"
FROM "ratings"
WHERE "book_id" = 33;

-- Find the same ratings dynamically using a subquery.
SELECT "rating"
FROM "ratings"
WHERE "book_id" = (
    SELECT "id"
    FROM "books"
    WHERE "title" = 'In Memory of Memory'
);

-- Find the average rating for this book.
SELECT AVG("rating")
FROM "ratings"
WHERE "book_id" = (
    SELECT "id"
    FROM "books"
    WHERE "title" = 'In Memory of Memory'
);


/* ============================================================
   SUBQUERIES: finding the author of Flights
   ============================================================ */

-- Find the id of Flights.
SELECT "id"
FROM "books"
WHERE "title" = 'Flights';

-- Find the author_id for Flights.
SELECT "author_id"
FROM "authored"
WHERE "book_id" = (
    SELECT "id"
    FROM "books"
    WHERE "title" = 'Flights'
);

-- Find the author's name for Flights.
SELECT "name"
FROM "authors"
WHERE "id" = (
    SELECT "author_id"
    FROM "authored"
    WHERE "book_id" = (
        SELECT "id"
        FROM "books"
        WHERE "title" = 'Flights'
    )
);


/* ============================================================
   SUBQUERIES: finding the author of The Birthday Party
   ============================================================ */

-- Find the id of The Birthday Party.
SELECT "id"
FROM "books"
WHERE "title" = 'The Birthday Party';

-- Find the author_id for The Birthday Party.
SELECT "author_id"
FROM "authored"
WHERE "book_id" = (
    SELECT "id"
    FROM "books"
    WHERE "title" = 'The Birthday Party'
);

-- Find the author's name for The Birthday Party.
SELECT "name"
FROM "authors"
WHERE "id" = (
    SELECT "author_id"
    FROM "authored"
    WHERE "book_id" = (
        SELECT "id"
        FROM "books"
        WHERE "title" = 'The Birthday Party'
    )
);


/* ============================================================
   SUBQUERIES and IN: books by Fernanda Melchor
   ============================================================ */

-- Find Fernanda Melchor's author id.
SELECT "id"
FROM "authors"
WHERE "name" = 'Fernanda Melchor';

-- Find the ids of books written by Fernanda Melchor.
SELECT "book_id"
FROM "authored"
WHERE "author_id" = (
    SELECT "id"
    FROM "authors"
    WHERE "name" = 'Fernanda Melchor'
);

-- Find the titles of those books using IN.
SELECT "title"
FROM "books"
WHERE "id" IN (
    SELECT "book_id"
    FROM "authored"
    WHERE "author_id" = (
        SELECT "id"
        FROM "authors"
        WHERE "name" = 'Fernanda Melchor'
    )
);


/* ============================================================
   PART 2 — sea_lions.db
   JOINs
   Before running this section, open sea_lions.db in SQLite.
   ============================================================ */

-- View the sea_lions table.
SELECT *
FROM "sea_lions";

-- View the migrations table.
SELECT *
FROM "migrations";

-- JOIN (INNER JOIN): combine matching rows from both tables.
SELECT *
FROM "sea_lions"
JOIN "migrations"
    ON "migrations"."id" = "sea_lions"."id";

-- LEFT JOIN: keep every row from sea_lions.
SELECT *
FROM "sea_lions"
LEFT JOIN "migrations"
    ON "migrations"."id" = "sea_lions"."id";

-- RIGHT JOIN: keep every row from migrations.
SELECT *
FROM "sea_lions"
RIGHT JOIN "migrations"
    ON "migrations"."id" = "sea_lions"."id";

-- FULL JOIN: keep all rows from both tables.
SELECT *
FROM "sea_lions"
FULL JOIN "migrations"
    ON "migrations"."id" = "sea_lions"."id";

-- FULL JOIN is also demonstrated again when discussing result sets.
SELECT *
FROM "sea_lions"
FULL JOIN "migrations"
    ON "migrations"."id" = "sea_lions"."id";

-- NATURAL JOIN: match columns with the same name (id).
SELECT *
FROM "sea_lions"
NATURAL JOIN "migrations";


/* ============================================================
   PART 3 — longlist.db
   SETS: UNION, INTERSECT, EXCEPT
   Switch back to longlist.db before running this section.
   ============================================================ */

-- View all translator names.
SELECT "name"
FROM "translators";

-- View all author names.
SELECT "name"
FROM "authors";

-- UNION: combine translators and authors.
SELECT "name"
FROM "translators"
UNION
SELECT "name"
FROM "authors";

-- Add a profession column to distinguish authors from translators.
SELECT 'author' AS "profession", "name"
FROM "authors"
UNION
SELECT 'translator' AS "profession", "name"
FROM "translators";

-- INTERSECT: find people who are both authors and translators.
SELECT "name"
FROM "authors"
INTERSECT
SELECT "name"
FROM "translators";

-- EXCEPT: find authors who are not translators.
SELECT "name"
FROM "authors"
EXCEPT
SELECT "name"
FROM "translators";

-- EXCEPT: find translators who are not authors.
SELECT "name"
FROM "translators"
EXCEPT
SELECT "name"
FROM "authors";


/* ============================================================
   SETS: books translated by both Sophie Hughes and Margaret Jull Costa
   ============================================================ */

-- Find the book ids translated by Sophie Hughes,
-- then intersect them with the book ids translated by Margaret Jull Costa.
SELECT "book_id"
FROM "translated"
WHERE "translator_id" = (
    SELECT "id"
    FROM "translators"
    WHERE "name" = 'Sophie Hughes'
)
INTERSECT
SELECT "book_id"
FROM "translated"
WHERE "translator_id" = (
    SELECT "id"
    FROM "translators"
    WHERE "name" = 'Margaret Jull Costa'
);


/* ============================================================
   PART 4 — longlist.db
   GROUPS: GROUP BY, HAVING, COUNT, ORDER BY
   ============================================================ */

-- Average rating across the entire ratings table.
SELECT AVG("rating")
FROM "ratings";

-- Average rating for each book.
SELECT "book_id", AVG("rating") AS "average rating"
FROM "ratings"
GROUP BY "book_id";

-- Average rating for each book, rounded to two decimal places.
SELECT "book_id", ROUND(AVG("rating"), 2) AS "average rating"
FROM "ratings"
GROUP BY "book_id";

-- Keep only books with an average rating greater than 4.0.
-- HAVING filters groups; WHERE filters individual rows.
SELECT "book_id", ROUND(AVG("rating"), 2) AS "average rating"
FROM "ratings"
GROUP BY "book_id"
HAVING "average rating" > 4.0;

-- Count the number of ratings for each book.
SELECT "book_id", COUNT("rating")
FROM "ratings"
GROUP BY "book_id";

-- Final example: filter groups by average rating and sort
-- from highest average rating to lowest.
SELECT "book_id", ROUND(AVG("rating"), 2) AS "average rating"
FROM "ratings"
GROUP BY "book_id"
HAVING "average rating" > 4.0
ORDER BY "average rating" DESC;
