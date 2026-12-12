SELECT
    NULLIF(BTRIM(id), '')::INT AS rating_id,
    NULLIF(BTRIM(user_id), '')::INT AS user_id,
    NULLIF(BTRIM(movie_id), '')::INT AS movie_id,
    NULLIF(BTRIM(rating), '')::NUMERIC(2,1) AS rating,
    NULLIF(BTRIM(rated_at), '')::TIMESTAMP AS rated_at
FROM {{ source('bronze', 'ratings') }}
WHERE NULLIF(BTRIM(id), '') IS NOT NULL
  AND NULLIF(BTRIM(user_id), '') IS NOT NULL
  AND NULLIF(BTRIM(movie_id), '') IS NOT NULL
  AND NULLIF(BTRIM(rating), '') IS NOT NULL
  AND NULLIF(BTRIM(rated_at), '') IS NOT NULL
