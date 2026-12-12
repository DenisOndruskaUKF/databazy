SELECT
    NULLIF(BTRIM(id), '')::INT AS user_id,
    NULLIF(BTRIM(age), '')::INT AS age,
    UPPER(NULLIF(BTRIM(gender), ''))::CHAR(1) AS gender,
    NULLIF(BTRIM(occupation_id), '')::INT AS occupation_id,
    NULLIF(BTRIM(zip_code), '') AS zip_code
FROM {{ source('bronze', 'users') }}
WHERE NULLIF(BTRIM(id), '') IS NOT NULL
