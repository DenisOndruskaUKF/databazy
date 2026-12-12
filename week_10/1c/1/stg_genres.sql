SELECT
    NULLIF(BTRIM(id), '')::INT AS genre_id,
    COALESCE(NULLIF(BTRIM(name), ''), 'unknown') AS genre_name
FROM {{ source('bronze', 'genres') }}
WHERE NULLIF(BTRIM(id), '') IS NOT NULL
