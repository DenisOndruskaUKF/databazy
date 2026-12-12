\set ON_ERROR_STOP ON
\encoding UTF8

CREATE SCHEMA IF NOT EXISTS silver;

BEGIN;

DROP TABLE IF EXISTS silver.stg_ratings;
DROP TABLE IF EXISTS silver.stg_genres_movies;
DROP TABLE IF EXISTS silver.stg_genres;
DROP TABLE IF EXISTS silver.stg_movies;
DROP TABLE IF EXISTS silver.stg_users;
DROP TABLE IF EXISTS silver.stg_age_groups;
DROP TABLE IF EXISTS silver.stg_occupations;

CREATE TABLE silver.stg_users (
    user_id INT PRIMARY KEY,
    age INT,
    gender CHAR(1),
    occupation_id INT,
    zip_code VARCHAR(10)
);

INSERT INTO silver.stg_users (user_id, age, gender, occupation_id, zip_code)
SELECT
    NULLIF(BTRIM(id), '')::INT,
    NULLIF(BTRIM(age), '')::INT,
    UPPER(NULLIF(BTRIM(gender), ''))::CHAR(1),
    NULLIF(BTRIM(occupation_id), '')::INT,
    NULLIF(BTRIM(zip_code), '')
FROM bronze.users
WHERE NULLIF(BTRIM(id), '') IS NOT NULL;

CREATE TABLE silver.stg_age_groups (
    age_group_id INT PRIMARY KEY,
    age_group_name VARCHAR(20) NOT NULL
);

INSERT INTO silver.stg_age_groups (age_group_id, age_group_name)
SELECT
    NULLIF(BTRIM(id), '')::INT,
    COALESCE(NULLIF(BTRIM(name), ''), 'unknown')
FROM bronze.age_group
WHERE NULLIF(BTRIM(id), '') IS NOT NULL;

CREATE TABLE silver.stg_occupations (
    occupation_id INT PRIMARY KEY,
    occupation_name VARCHAR(50) NOT NULL
);

INSERT INTO silver.stg_occupations (occupation_id, occupation_name)
SELECT
    NULLIF(BTRIM(id), '')::INT,
    COALESCE(NULLIF(BTRIM(name), ''), 'unknown')
FROM bronze.occupations
WHERE NULLIF(BTRIM(id), '') IS NOT NULL;

CREATE TABLE silver.stg_movies (
    movie_id INT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    release_year INT
);

INSERT INTO silver.stg_movies (movie_id, title, release_year)
SELECT
    NULLIF(BTRIM(id), '')::INT,
    COALESCE(NULLIF(BTRIM(title), ''), 'unknown'),
    NULLIF(BTRIM(release_year), '')::INT
FROM bronze.movies
WHERE NULLIF(BTRIM(id), '') IS NOT NULL;

CREATE TABLE silver.stg_genres (
    genre_id INT PRIMARY KEY,
    genre_name VARCHAR(50) NOT NULL
);

INSERT INTO silver.stg_genres (genre_id, genre_name)
SELECT
    NULLIF(BTRIM(id), '')::INT,
    COALESCE(NULLIF(BTRIM(name), ''), 'unknown')
FROM bronze.genres
WHERE NULLIF(BTRIM(id), '') IS NOT NULL;

CREATE TABLE silver.stg_genres_movies (
    id INT PRIMARY KEY,
    movie_id INT NOT NULL,
    genre_id INT NOT NULL
);

INSERT INTO silver.stg_genres_movies (id, movie_id, genre_id)
SELECT
    NULLIF(BTRIM(id), '')::INT,
    NULLIF(BTRIM(movie_id), '')::INT,
    NULLIF(BTRIM(genre_id), '')::INT
FROM bronze.genres_movies
WHERE NULLIF(BTRIM(id), '') IS NOT NULL
  AND NULLIF(BTRIM(movie_id), '') IS NOT NULL
  AND NULLIF(BTRIM(genre_id), '') IS NOT NULL;

CREATE TABLE silver.stg_ratings (
    rating_id INT PRIMARY KEY,
    user_id INT NOT NULL,
    movie_id INT NOT NULL,
    rating NUMERIC(2,1) NOT NULL CHECK (rating BETWEEN 1 AND 5),
    rated_at TIMESTAMP NOT NULL
);

INSERT INTO silver.stg_ratings (rating_id, user_id, movie_id, rating, rated_at)
SELECT
    NULLIF(BTRIM(id), '')::INT,
    NULLIF(BTRIM(user_id), '')::INT,
    NULLIF(BTRIM(movie_id), '')::INT,
    NULLIF(BTRIM(rating), '')::NUMERIC(2,1),
    NULLIF(BTRIM(rated_at), '')::TIMESTAMP
FROM bronze.ratings
WHERE NULLIF(BTRIM(id), '') IS NOT NULL
  AND NULLIF(BTRIM(user_id), '') IS NOT NULL
  AND NULLIF(BTRIM(movie_id), '') IS NOT NULL
  AND NULLIF(BTRIM(rating), '') IS NOT NULL
  AND NULLIF(BTRIM(rated_at), '') IS NOT NULL;

COMMIT;

