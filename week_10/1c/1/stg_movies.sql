SELECT
    NULLIF(BTRIM(id), '')::INT AS movie_id,
    COALESCE(NULLIF(BTRIM(title), ''), 'unknown') AS title,
    NULLIF(BTRIM(release_year), '')::INT AS release_year
FROM {{ source('bronze', 'movies') }}
WHERE NULLIF(BTRIM(id), '') IS NOT NULL
