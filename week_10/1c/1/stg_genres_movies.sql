SELECT
    NULLIF(BTRIM(id), '')::INT AS id,
    NULLIF(BTRIM(movie_id), '')::INT AS movie_id,
    NULLIF(BTRIM(genre_id), '')::INT AS genre_id
FROM {{ source('bronze', 'genres_movies') }}
WHERE NULLIF(BTRIM(id), '') IS NOT NULL
  AND NULLIF(BTRIM(movie_id), '') IS NOT NULL
  AND NULLIF(BTRIM(genre_id), '') IS NOT NULL
