-- CS50 SQL - Lecture 6: Scaling

SHOW DATABASES;

CREATE DATABASE `mbta`;

SHOW DATABASES;

USE `mbta`;

CREATE TABLE `cards` (
    `id` INT AUTO_INCREMENT,
    PRIMARY KEY(`id`)
);

SHOW TABLES;
DESCRIBE `cards`;

CREATE TABLE `stations` (
    `id` INT AUTO_INCREMENT,
    `name` VARCHAR(32) NOT NULL UNIQUE,
    `line` ENUM('blue', 'green', 'orange', 'red') NOT NULL,
    PRIMARY KEY(`id`)
);

SHOW TABLES;
DESCRIBE `stations`;

CREATE TABLE `swipes` (
    `id` INT AUTO_INCREMENT,
    `card_id` INT,
    `station_id` INT,
    `type` ENUM('enter', 'exit', 'deposit') NOT NULL,
    `datetime` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `amount` DECIMAL(5,2) NOT NULL CHECK(`amount` != 0),
    PRIMARY KEY(`id`),
    FOREIGN KEY(`station_id`) REFERENCES `stations`(`id`),
    FOREIGN KEY(`card_id`) REFERENCES `cards`(`id`)
);

SHOW TABLES;
DESCRIBE `swipes`;

-- CS50 SQL - Lecture 6: Scaling
-- MySQL / altering the MBTA stations table.

USE `mbta`;

ALTER TABLE `stations`
MODIFY `line` ENUM('blue', 'green', 'orange', 'red', 'silver') NOT NULL;

DESCRIBE `stations`;

-- CS50 SQL - Lecture 6: Scaling
-- MySQL / stored procedures.
-- Requires the MFA database and collections table from support/01_mfa_setup.sql.

SHOW DATABASES;

USE `mfa`;

SHOW TABLES;
DESCRIBE `collections`;

ALTER TABLE `collections`
ADD COLUMN `deleted` TINYINT DEFAULT 0;

DESCRIBE `collections`;

DELIMITER //

CREATE PROCEDURE `current_collection`()
BEGIN
    SELECT `title`, `accession_number`, `acquired`
    FROM `collections`
    WHERE `deleted` = 0;
END//

DELIMITER ;

CALL `current_collection`();

UPDATE `collections`
SET `deleted` = 1
WHERE `title` = 'Farmers working at dawn';

CALL `current_collection`();

CREATE TABLE `transactions` (
    `id` INT AUTO_INCREMENT,
    `title` VARCHAR(64) NOT NULL,
    `action` ENUM('bought', 'sold') NOT NULL,
    PRIMARY KEY(`id`)
);

DELIMITER //

CREATE PROCEDURE `sell`(IN `sold_id` INT)
BEGIN
    UPDATE `collections`
    SET `deleted` = 1
    WHERE `id` = `sold_id`;

    INSERT INTO `transactions` (`title`, `action`)
    VALUES (
        (SELECT `title` FROM `collections` WHERE `id` = `sold_id`),
        'sold'
    );
END//

DELIMITER ;

SHOW TABLES;
SELECT * FROM `collections`;

CALL `sell`(2);

SELECT * FROM `collections`;
SELECT * FROM `transactions`;

-- CS50 SQL - Lecture 6: Scaling
-- Run this file as the MySQL administrator (root).

CREATE USER 'carter' IDENTIFIED BY 'password';

-- CS50 SQL - Lecture 6: Scaling
-- Run after logging in as carter, before the administrator grants access.
-- Carter should not yet see the rideshare database.

SHOW DATABASES;

-- CS50 SQL - Lecture 6: Scaling
-- Run this file as the MySQL administrator (root).
-- Requires support/02_rideshare_setup.sql.
-- This is the administrator's view of the database before granting access.

SHOW DATABASES;

USE `rideshare`;

SELECT * FROM `rides`;
SELECT * FROM `analysis`;

GRANT SELECT ON `rideshare`.`analysis` TO 'carter';

-- CS50 SQL - Lecture 6: Scaling
-- Run after the administrator grants SELECT on the analysis view.
-- The final SELECT is intentionally expected to fail: carter has no
-- SELECT permission on the original rides table.

SHOW DATABASES;

USE `rideshare`;

SHOW TABLES;

SELECT * FROM `analysis`;

SELECT * FROM `rides`;

-- CS50 SQL - Lecture 6: Scaling
-- Illustrative login-query examples discussed during the lecture.
-- These statements require a users table with user and password columns.

SELECT `id` FROM `users`
WHERE `user` = 'Carter' AND `password` = 'password';

SELECT `id` FROM `users`
WHERE `user` = 'Carter' AND `password` = 'password' OR '1' = '1';

-- CS50 SQL - Lecture 6: Scaling
-- MySQL / SQL injection demonstration.
-- Requires support/03_bank_setup.sql.

USE `bank`;

SELECT * FROM `accounts`;

SELECT * FROM `accounts`
WHERE `id` = 1;

SELECT * FROM `accounts`
WHERE `id` = 1 UNION SELECT * FROM `accounts`;

-- CS50 SQL - Lecture 6: Scaling
-- MySQL / prepared statements.
-- Requires support/03_bank_setup.sql.

USE `bank`;

PREPARE `balance_check`
FROM 'SELECT * FROM `accounts` WHERE `id` = ?';

SET @id = 1;
EXECUTE `balance_check` USING @id;

SET @id = '1 UNION SELECT * FROM `accounts`';
EXECUTE `balance_check` USING @id;

