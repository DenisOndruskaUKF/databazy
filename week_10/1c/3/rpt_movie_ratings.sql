{{ config(materialized='view') }}

SELECT
    dm.movie_id,
    dm.title,
    dm.release_year,
    dm.genre_name,
    COUNT(*) AS total_ratings,
    ROUND(AVG(f.rating), 2) AS avg_rating
FROM {{ ref('fact_rating') }} f
JOIN {{ ref('dim_movie') }} dm ON dm.movie_sk = f.movie_sk
GROUP BY dm.movie_id, dm.title, dm.release_year, dm.genre_name
ORDER BY total_ratings DESC, avg_rating DESC
