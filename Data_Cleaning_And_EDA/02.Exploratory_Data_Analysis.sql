-- US WARN notices | 02: Exploratory data analysis (MySQL 8.0+)
-- Run 01.Data_Cleaning.sql first. All queries use the typed cleaned table.
-- NULL is unknown, not zero; categories are conservative analyst-defined groupings.
USE warn_analytics;

-- 1. Coverage and basic descriptive statistics.
SELECT COUNT(*) AS notice_count, 
	   COUNT(DISTINCT state) AS jurisdictions,
       COUNT(employees_affected) AS notices_with_count,
       SUM(employees_affected IS NULL) AS notices_without_count,
       SUM(employees_affected) AS reported_affected_sum,
       ROUND(AVG(employees_affected), 2) AS mean_reported_affected,
       MAX(employees_affected) AS largest_reported_count,
       MIN(notice_date) AS first_notice, MAX(notice_date) AS last_notice
FROM warn_notices_cleaned;

-- 2. Largest individual notices, including future scheduled reductions if present.
SELECT id, company, state, location, notice_date, effective_date,
       notice_category, employees_affected, possible_duplicate
FROM warn_notices_cleaned
WHERE employees_affected IS NOT NULL
ORDER BY employees_affected DESC, id 
LIMIT 15;

-- 3. Which employer labels have the largest reported totals?
-- Canonical labels are publisher-provided, not verified legal entity IDs.
-- Generic labels (e.g. "Update") can exist; this is a label ranking, not entity resolution.
SELECT company_canonical, COUNT(*) AS notices,
       COUNT(employees_affected) AS notices_with_count,
       SUM(employees_affected) AS reported_affected_sum
FROM warn_notices_cleaned
WHERE company_canonical IS NOT NULL AND employees_affected IS NOT NULL
GROUP BY company_canonical
ORDER BY reported_affected_sum DESC, company_canonical 
LIMIT 20;

-- 4. Geographic coverage: compare counts and completeness by state.
SELECT state, COUNT(*) AS notices, 
	   SUM(employees_affected) AS reported_affected_sum,
       ROUND(100.0 * COUNT(employees_affected) / COUNT(*), 2) AS count_coverage_pct,
       ROUND(AVG(employees_affected), 2) AS mean_per_known_notice
FROM warn_notices_cleaned
GROUP BY state 
ORDER BY reported_affected_sum DESC, state;

-- 5. Largest reported locations within states (location is a source text field,
-- not a consistently geocoded city; exclude missing/contaminated location fields).
SELECT state, 
	   location, 
       COUNT(*) AS notices, 
       SUM(employees_affected) AS reported_affected_sum
FROM warn_notices_cleaned
WHERE location IS NOT NULL AND employees_affected IS NOT NULL
GROUP BY state, location 
ORDER BY reported_affected_sum DESC, state, location 
LIMIT 20;

-- 6. Notice categories, including missing/unclassified labels.
SELECT notice_category, 
	   COUNT(*) AS notices, 
       COUNT(employees_affected) AS known_counts,
       SUM(employees_affected) AS reported_affected_sum,
       ROUND(AVG(employees_affected), 2) AS mean_reported_affected
FROM warn_notices_cleaned 
GROUP BY notice_category 
ORDER BY notices DESC;

-- 7. Filing-year trend. Years at the edges may be incomplete; no missing dates imputed.
SELECT YEAR(notice_date) AS notice_year, 
	   COUNT(*) AS notices,
       COUNT(employees_affected) AS known_counts, 
       SUM(employees_affected) AS reported_affected_sum
FROM warn_notices_cleaned 
WHERE notice_date IS NOT NULL
GROUP BY YEAR(notice_date) 
ORDER BY notice_year;

-- 8. Effective-year trend is distinct from filing year, and can include future dates.
SELECT YEAR(effective_date) AS effective_year, 
	   COUNT(*) AS notices,
       SUM(employees_affected) AS reported_affected_sum
FROM warn_notices_cleaned 
WHERE effective_date IS NOT NULL
GROUP BY YEAR(effective_date) 
ORDER BY effective_year;

-- 9. Year-over-year filing volume and reported counts using LAG.
-- Compare only adjacent calendar years; a zero or missing baseline yields NULL.
WITH yearly AS (
    SELECT YEAR(notice_date) AS notice_year, 
		   COUNT(*) AS notices,
           SUM(employees_affected) AS reported_affected_sum
    FROM warn_notices_cleaned 
    WHERE notice_date IS NOT NULL 
    GROUP BY YEAR(notice_date)
), compared AS (
    SELECT yearly.*, LAG(notice_year) OVER (ORDER BY notice_year) AS previous_year,
           LAG(reported_affected_sum) OVER (ORDER BY notice_year) AS previous_total
    FROM yearly
)
SELECT notice_year, 
	   notices, 
       reported_affected_sum,
       CASE WHEN previous_year = notice_year - 1 THEN
           ROUND(100.0 * (reported_affected_sum - previous_total) / NULLIF(previous_total, 0), 2)
       END AS yoy_reported_pct
FROM compared 
ORDER BY notice_year;

-- 10. Annual employer-label rankings using DENSE_RANK; ties are retained.
WITH annual_company AS (
    SELECT YEAR(notice_date) AS notice_year, 
		   company_canonical,
           SUM(employees_affected) AS reported_affected_sum
    FROM warn_notices_cleaned
    WHERE notice_date IS NOT NULL AND company_canonical IS NOT NULL
      AND employees_affected IS NOT NULL
    GROUP BY YEAR(notice_date), company_canonical
), ranked AS (
    SELECT annual_company.*, 
		DENSE_RANK() OVER (
        PARTITION BY notice_year 
        ORDER BY reported_affected_sum DESC
    ) AS annual_rank
    FROM annual_company
)
SELECT notice_year, 
	company_canonical, 
    reported_affected_sum, 
    annual_rank
FROM ranked 
WHERE annual_rank <= 3 
ORDER BY notice_year, annual_rank, company_canonical;

-- 11. Monthly totals and cumulative reported counts (observed filing months only).
WITH monthly AS (
    SELECT DATE_FORMAT(notice_date, '%Y-%m') AS notice_month, 
		   COUNT(*) AS notices,
           COUNT(employees_affected) AS known_counts, 
           SUM(employees_affected) AS reported_affected_sum
    FROM warn_notices_cleaned 
    WHERE notice_date IS NOT NULL
    GROUP BY DATE_FORMAT(notice_date, '%Y-%m')
)
SELECT notice_month, 
	notices, 
    known_counts, 
    reported_affected_sum,
	SUM(reported_affected_sum) OVER (ORDER BY notice_month ROWS UNBOUNDED PRECEDING) AS cumulative_reported
FROM monthly 
ORDER BY notice_month;

-- 12. Lead time between filing and effective dates. Negative values are not
-- necessarily errors or legal violations: late reports/amendments may occur.
WITH lead_buckets AS (
    SELECT state, CASE
        WHEN notice_lead_days IS NULL THEN 'Unknown'
        WHEN notice_lead_days < 0 THEN 'Negative'
        WHEN notice_lead_days = 0 THEN 'Same day'
        WHEN notice_lead_days < 30 THEN '1-29 days'
        WHEN notice_lead_days < 60 THEN '30-59 days'
        ELSE '60+ days' END AS lead_bucket
    FROM warn_notices_cleaned
)
SELECT lead_bucket, 
	   COUNT(*) AS notices 
FROM lead_buckets
GROUP BY lead_bucket 
ORDER BY notices DESC;

SELECT state, COUNT(notice_lead_days) AS paired_dates,
       SUM(notice_lead_days < 0) AS negative_intervals,
       ROUND(AVG(CASE WHEN notice_lead_days >= 0 THEN notice_lead_days END), 2) AS mean_nonnegative_days
FROM warn_notices_cleaned 
GROUP BY state 
ORDER BY paired_dates DESC, state;

-- 13. Sensitivity check: excluding ALL members of possible duplicate groups is
-- not a corrected total; it illustrates how much those flagged rows contribute.
SELECT COUNT(*) AS notices,
       SUM(employees_affected) AS all_reported,
       SUM(CASE WHEN possible_duplicate = 0 THEN employees_affected END) AS excluding_flagged_groups,
       SUM(CASE WHEN possible_duplicate = 1 THEN employees_affected END) AS flagged_group_contribution
FROM warn_notices_cleaned;

-- 14. Data quality by jurisdiction, with missingness rates.
SELECT state, COUNT(*) AS notices,
       ROUND(100.0 * SUM(employees_affected IS NULL) / COUNT(*), 2) AS missing_count_pct,
       ROUND(100.0 * SUM(effective_date IS NULL) / COUNT(*), 2) AS missing_effective_date_pct,
       SUM(company_text_issue) AS company_issues, SUM(location_text_issue) AS location_issues,
       SUM(notice_type_text_issue) AS type_issues, SUM(possible_duplicate) AS flagged_notices
FROM warn_notices_cleaned 
GROUP BY state 
ORDER BY missing_count_pct DESC, state;