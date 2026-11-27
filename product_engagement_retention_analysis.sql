USE product_analytics;

DESCRIBE users;
DESCRIBE user_events;
DESCRIBE ab_test_results;
DESCRIBE users;
DESCRIBE user_events;
DESCRIBE users;

-- =========================================================
-- PROJECT: Product Engagement & Retention Analysis
-- DATABASE: product_analytics
-- TOOL: MySQL Workbench
-- DATA: Synthetic practice dataset
-- =========================================================

USE product_analytics;


-- =========================================================
-- 01. DATABASE AND TABLE EXPLORATION
-- =========================================================

SHOW TABLES;

DESCRIBE users;
DESCRIBE user_events;

SELECT * FROM users;

SELECT * FROM user_events;


-- =========================================================
-- 02. DAILY ACTIVE USERS (DAU)
-- =========================================================

SELECT
    event_date,
    COUNT(DISTINCT user_id) AS dau
FROM user_events
WHERE event_name IN ('app_open', 'video_view', 'like')
GROUP BY event_date
ORDER BY event_date;


-- =========================================================
-- 03. DAY 1 (D1) RETENTION
-- =========================================================

SELECT
    COUNT(DISTINCT u.user_id) AS total_users,
    COUNT(DISTINCT CASE
        WHEN e.event_date = DATE_ADD(u.signup_date, INTERVAL 1 DAY)
        THEN u.user_id
    END) AS returned_users,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN e.event_date = DATE_ADD(u.signup_date, INTERVAL 1 DAY)
            THEN u.user_id
        END) * 100.0 / COUNT(DISTINCT u.user_id),
        2
    ) AS d1_retention_rate
FROM users u
LEFT JOIN user_events e
    ON u.user_id = e.user_id
        AND e.event_date = DATE_ADD(u.signup_date, INTERVAL 1 DAY)
    AND e.event_name IN ('app_open', 'video_view', 'like')
WHERE u.signup_date <= (
    SELECT DATE_SUB(MAX(event_date), INTERVAL 1 DAY)
    FROM user_events
);


-- =========================================================
-- 04. DAY 7 (D7) RETENTION
-- Only users with a complete 7-day observation window
-- =========================================================

SELECT
    COUNT(DISTINCT u.user_id) AS total_users,
    COUNT(DISTINCT CASE
        WHEN e.event_date = DATE_ADD(u.signup_date, INTERVAL 7 DAY)
        THEN u.user_id
    END) AS returned_users,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN e.event_date = DATE_ADD(u.signup_date, INTERVAL 7 DAY)
            THEN u.user_id
        END) * 100.0 / COUNT(DISTINCT u.user_id),
        2
    ) AS d7_retention_rate
FROM users u
LEFT JOIN user_events e
    ON u.user_id = e.user_id
    AND e.event_date = DATE_ADD(u.signup_date, INTERVAL 7 DAY)
    AND e.event_name IN ('app_open', 'video_view', 'like')
WHERE u.signup_date <= '2026-11-23';


-- =========================================================
-- 05. COHORT RETENTION ANALYSIS
-- =========================================================

SELECT
    u.signup_date AS cohort_date,

    COUNT(DISTINCT u.user_id) AS cohort_users,

    COUNT(DISTINCT CASE
        WHEN e.event_date = DATE_ADD(u.signup_date, INTERVAL 1 DAY)
        THEN u.user_id
    END) AS d1_returned_users,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN e.event_date = DATE_ADD(u.signup_date, INTERVAL 1 DAY)
            THEN u.user_id
        END) * 100.0 / COUNT(DISTINCT u.user_id),
        2
    ) AS d1_retention_rate,

    COUNT(DISTINCT CASE
        WHEN e.event_date = DATE_ADD(u.signup_date, INTERVAL 7 DAY)
        THEN u.user_id
    END) AS d7_returned_users,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN e.event_date = DATE_ADD(u.signup_date, INTERVAL 7 DAY)
            THEN u.user_id
        END) * 100.0 / COUNT(DISTINCT u.user_id),
        2
    ) AS d7_retention_rate

FROM users u
LEFT JOIN user_events e
    ON u.user_id = e.user_id
    AND e.event_name IN ('app_open', 'video_view', 'like')
WHERE u.signup_date <= '2026-11-23'
GROUP BY u.signup_date
ORDER BY cohort_date;
-- =========================================================
-- 06. RETENTION BY DEVICE AND COUNTRY
-- =========================================================

SELECT
    u.device_type,
    u.country,
    COUNT(DISTINCT u.user_id) AS total_users,

    COUNT(DISTINCT CASE
        WHEN e.event_date = DATE_ADD(u.signup_date, INTERVAL 7 DAY)
        THEN u.user_id
    END) AS returned_users,

    ROUND(
        COUNT(DISTINCT CASE
            WHEN e.event_date = DATE_ADD(u.signup_date, INTERVAL 7 DAY)
            THEN u.user_id
        END) * 100.0 / COUNT(DISTINCT u.user_id),
        2
    ) AS d7_retention_rate

FROM users u
LEFT JOIN user_events e
    ON u.user_id = e.user_id
    AND e.event_date = DATE_ADD(u.signup_date, INTERVAL 7 DAY)
    AND e.event_name IN ('app_open', 'video_view', 'like')

WHERE u.signup_date <= '2026-11-23'

GROUP BY u.device_type, u.country
ORDER BY u.device_type, u.country;

-- =========================================================
-- 07. A/B TEST RESULTS
-- =========================================================

SELECT
    experiment_group,
    total_users,
    returned_users,
    ROUND(returned_users * 100.0 / total_users, 2)
        AS d7_retention_rate,
    avg_watch_time
FROM ab_test_results;


-- =========================================================
-- 08. A/B TEST: RETENTION UPLIFT
-- =========================================================

SELECT
    MAX(CASE
        WHEN experiment_group = 'Control'
        THEN ROUND(returned_users * 100.0 / total_users, 2)
    END) AS control_retention,

    MAX(CASE
        WHEN experiment_group = 'Experiment'
        THEN ROUND(returned_users * 100.0 / total_users, 2)
    END) AS experiment_retention,

    MAX(CASE
        WHEN experiment_group = 'Experiment'
        THEN ROUND(returned_users * 100.0 / total_users, 2)
    END)
    -
    MAX(CASE
        WHEN experiment_group = 'Control'
        THEN ROUND(returned_users * 100.0 / total_users, 2)
    END) AS absolute_uplift_pp

FROM ab_test_results;


-- =========================================================
-- 09. A/B TEST: GUARDRAIL METRICS
-- =========================================================

SELECT
    experiment_group,
    total_users,

    user_reports,
    ROUND(user_reports * 100.0 / total_users, 2)
        AS report_rate,

    app_crashes,
    ROUND(app_crashes * 100.0 / total_users, 2)
        AS crash_rate

FROM ab_test_results;

-- =========================================================
-- 10. USER ENGAGEMENT VS D7 RETENTION
-- Engaged = At least one video_view or like
-- between signup day and Day 6
-- =========================================================

WITH user_engagement AS (
    SELECT
        u.user_id,
        u.signup_date,

        MAX(CASE
            WHEN e.event_name IN ('video_view', 'like')
             AND e.event_date BETWEEN u.signup_date
                 AND DATE_ADD(u.signup_date, INTERVAL 6 DAY)
            THEN 1
            ELSE 0
        END) AS engaged,

        MAX(CASE
            WHEN e.event_name IN ('app_open', 'video_view', 'like')
             AND e.event_date = DATE_ADD(u.signup_date, INTERVAL 7 DAY)
            THEN 1
            ELSE 0
        END) AS returned_d7

    FROM users u
    LEFT JOIN user_events e
        ON u.user_id = e.user_id

    WHERE u.signup_date <= '2026-11-23'

    GROUP BY u.user_id, u.signup_date
)

SELECT
    CASE
        WHEN engaged = 1 THEN 'Engaged'
        ELSE 'Less Engaged'
    END AS user_group,

    COUNT(*) AS total_users,

    SUM(returned_d7) AS d7_returned,

    ROUND(
        SUM(returned_d7) * 100.0 / COUNT(*),
        2
    ) AS d7_retention_rate

FROM user_engagement

GROUP BY engaged
ORDER BY engaged DESC;



-- =========================================================
-- END OF PROJECT ANALYSIS
-- =========================================================
