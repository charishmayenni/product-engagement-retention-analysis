# Product Engagement & Retention Analysis

## Project Overview

This project analyzes user engagement, retention patterns, and A/B testing outcomes for a synthetic digital product dataset.

The objective is to understand how users interact with a product, identify retention trends, evaluate experimental changes, and translate data findings into actionable product recommendations.

## Project Details

- **Project:** Product Engagement & Retention Analysis
- **Database:** MySQL – `product_analytics`
- **Tool:** MySQL Workbench
- **Language:** SQL
- **Dataset:** Synthetic practice dataset

## Business Objectives

1. Measure daily active users (DAU).
2. Analyze Day 1 and Day 7 user retention.
3. Understand cohort-based retention patterns.
4. Compare retention across devices and countries.
5. Evaluate A/B testing performance.
6. Measure retention uplift and product guardrail metrics.
7. Understand the relationship between early engagement and user retention.

## Database Structure

The project uses three primary tables:

- `users` – User registration and demographic/device information.
- `user_events` – User activity and event tracking.
- `ab_test_results` – Experiment results, retention, watch time, reports, and crashes.

## Analysis Performed

The project consists of 10 SQL analysis sections:

1. Database and Table Exploration
2. Daily Active Users (DAU)
3. Day 1 (D1) Retention
4. Day 7 (D7) Retention
5. Cohort Retention Analysis
6. Retention by Device and Country
7. A/B Test Results
8. A/B Test: Retention Uplift
9. A/B Test: Guardrail Metrics
10. User Engagement vs D7 Retention

## Key Findings

### 1. A/B Testing – Retention Uplift

| Metric | Control | Experiment |
|---|---:|---:|
| D7 Retention | 35% | 42% |

- Absolute uplift: +7 percentage points.
- Relative uplift: +20%.

The experiment group demonstrated higher observed retention than the control group.

However, the previously calculated statistical test returned a p-value of 0.31, which does not establish statistical significance at the 5% level.

### 2. Guardrail Metrics

| Metric | Control | Experiment |
|---|---:|---:|
| User Report Rate | 4% | 9% |
| App Crash Rate | 2% | 5% |

Although retention improved, user reports and app crashes also increased.

This highlights the importance of monitoring product quality alongside engagement and retention.

### 3. Engagement vs Retention

| Metric | Engaged | Less Engaged |
|---|---:|---:|
| Total Users | 5 | 5 |
| D7 Returned Users | 3 | 2 |
| D7 Retention | 60% | 40% |

Engaged users demonstrated 20 percentage points higher observed D7 retention.

This suggests a positive association between early user engagement and retention, although the sample is too small to establish causation.

## Business Recommendations

1. Improve onboarding to encourage early user engagement.
2. Investigate the increase in app crashes and user reports in the experiment group.
3. Monitor D1 and D7 retention to identify opportunities for improvement.
4. Evaluate retention differences across devices and countries.
5. Conduct further controlled experiments before considering a full product rollout.
6. Track both engagement metrics and product quality indicators.

## Skills Demonstrated

- SQL querying and data exploration
- Aggregate functions and conditional logic
- Joins and Common Table Expressions (CTEs)
- Date-based analysis
- User retention and cohort analysis
- A/B testing and uplift calculations
- Product engagement analysis
- Business interpretation and recommendations

## Project Files

- `Product_Engagement_Retention_Analysis.sql` – Complete SQL analysis script.

## Analysis Screenshots

### 07. A/B Test Results
[View A/B Test Results](07_AB_Test_Results.png)

### 08. Retention Uplift
[View Retention Uplift](08_Retention_Uplift.png)

### 09. Guardrail Metrics
[View Guardrail Metrics](09_Guardrail_Metrics.png)

### 10. User Engagement vs D7 Retention
[View Engagement vs Retention](10_Engagement_vs_Retention.png)


## Conclusion

This project demonstrates how SQL can be used to analyze product engagement, measure user retention, evaluate experiments, and identify potential product improvements.

The analysis emphasizes that successful product decisions require balancing user retention, engagement, and overall product quality.

---

**Note:** This project uses synthetic practice data for analytical learning and portfolio demonstration.
