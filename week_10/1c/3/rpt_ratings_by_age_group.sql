{{ config(materialized='view') }}

SELECT
    a.age_group_id,
    du.age_group,
    COUNT(*) AS total_ratings,
    COUNT(DISTINCT f.user_sk) AS total_users,
    ROUND(AVG(f.rating), 2) AS avg_rating
FROM {{ ref('fact_rating') }} f
JOIN {{ ref('dim_user') }} du ON du.user_sk = f.user_sk
LEFT JOIN {{ ref('stg_age_group') }} a ON a.age_group_name = du.age_group
GROUP BY a.age_group_id, du.age_group
ORDER BY a.age_group_id
