SELECT
    NULLIF(BTRIM(id), '')::INT AS age_group_id,
    COALESCE(NULLIF(BTRIM(name), ''), 'unknown') AS age_group_name
FROM {{ source('bronze', 'age_group') }}
WHERE NULLIF(BTRIM(id), '') IS NOT NULL
