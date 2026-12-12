{{ config(materialized='view') }}

SELECT
    d.year,
    d.month,
    d.month_name,
    COUNT(*) AS total_ratings,
    COUNT(DISTINCT f.user_sk) AS active_users,
    ROUND(AVG(f.rating), 2) AS avg_rating
FROM {{ ref('fact_rating') }} f
JOIN {{ ref('dim_date') }} d ON d.date_id = f.date_id
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month
