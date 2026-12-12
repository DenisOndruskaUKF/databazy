SELECT
    NULLIF(BTRIM(id), '')::INT AS occupation_id,
    COALESCE(NULLIF(BTRIM(name), ''), 'unknown') AS occupation_name
FROM {{ source('bronze', 'occupations') }}
WHERE NULLIF(BTRIM(id), '') IS NOT NULL
