-- US WARN notices | 01: Data cleaning and quality validation
-- MySQL 8.0+ | Manual CSV import.
-- Run PART A only first. Then import warn_notices.csv into the existing
-- warn_analytics.warn_notices_raw table using a CSV-capable import client.
-- Map the 11 CSV headers to matching columns; leave raw_row_id unmapped.
-- Use UTF-8 and double-quote CSV enclosure. Do not append the same CSV twice.
-- Confirm import completeness (61,431 rows and unique IDs for this snapshot).
-- Then select and run PART B. Rerunning B preserves the raw table.

-- ==================== PART A: RAW TABLE SETUP ====================
CREATE DATABASE IF NOT EXISTS warn_analytics CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;
USE warn_analytics;
CREATE TABLE IF NOT EXISTS warn_notices_raw (
    raw_row_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id LONGTEXT NULL,
    state LONGTEXT NULL,
    company LONGTEXT NULL,
    company_canonical LONGTEXT NULL,
    company_dba LONGTEXT NULL,
    location LONGTEXT NULL,
    employees_affected LONGTEXT NULL,
    notice_date LONGTEXT NULL,
    effective_date LONGTEXT NULL,
    notice_type LONGTEXT NULL,
    first_seen LONGTEXT NULL
) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;

-- STOP HERE ON THE FIRST RUN: import the CSV into the existing raw table.
-- Verify the import by executing the following query after the wizard finishes.
USE warn_analytics;
SELECT COUNT(*) AS imported_rows, 
	   COUNT(DISTINCT id) AS unique_source_ids
FROM warn_notices_raw;
-- Expected: 61431 rows, 61431 unique source IDs. Check import errors too.

-- ==================== PART B: CLEAN THE IMPORTED DATA ====================
-- Run this section ONLY after verifying the raw import.
USE warn_analytics;
DROP TABLE IF EXISTS warn_notices_cleaned;
DROP TABLE IF EXISTS warn_notices_stage;

-- Some CSV clients import blank fields as NULL instead of empty strings.
-- Normalize those representations in a session-local copy, not the raw table.
DROP TEMPORARY TABLE IF EXISTS warn_import_normalized;
CREATE TEMPORARY TABLE warn_import_normalized AS
SELECT raw_row_id,
       COALESCE(id, '') AS id,
       COALESCE(state, '') AS state,
       COALESCE(company, '') AS company,
       COALESCE(company_canonical, '') AS company_canonical,
       COALESCE(company_dba, '') AS company_dba,
       COALESCE(location, '') AS location,
       COALESCE(employees_affected, '') AS employees_affected,
       COALESCE(notice_date, '') AS notice_date,
       COALESCE(effective_date, '') AS effective_date,
       COALESCE(notice_type, '') AS notice_type,
       COALESCE(first_seen, '') AS first_seen
FROM warn_notices_raw;

-- Checking
SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT id) AS unique_ids
FROM warn_import_normalized;

-- Checking duplicates: ID
SELECT id, 
	   COUNT(*) AS copies 
FROM warn_import_normalized 
GROUP BY id 
HAVING COUNT(*) > 1;

-- 2. Profile missing fields and invalid formats before applying conversions.
SELECT SUM(TRIM(company_dba) = '') AS missing_dba,
       SUM(TRIM(location) = '') AS blank_location,
       SUM(TRIM(employees_affected) = '') AS missing_affected,
       SUM(TRIM(notice_date) = '') AS missing_notice_date,
       SUM(TRIM(effective_date) = '') AS missing_effective_date,
       SUM(TRIM(notice_type) = '') AS blank_type
FROM warn_import_normalized;

-- Validate numeric, date, and timestamp formats before data type conversion.
-- Identify records containing unexpected formats using regular expressions.
-- Exclude blank employee counts and dates from format-error detection.
-- This query is diagnostic only and does not modify the dataset.
SELECT raw_row_id, id, 
	employees_affected, 
    notice_date, 
    effective_date, 
    first_seen
FROM warn_import_normalized
WHERE (employees_affected <> '' AND NOT REGEXP_LIKE(employees_affected, '^[0-9]+$', 'c'))
   OR (notice_date <> '' AND NOT REGEXP_LIKE(notice_date, '^[0-9]{4}-[0-9]{2}-[0-9]{2}$', 'c'))
   OR (effective_date <> '' AND NOT REGEXP_LIKE(effective_date, '^[0-9]{4}-[0-9]{2}-[0-9]{2}$', 'c'))
   OR NOT REGEXP_LIKE(first_seen, '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}([.][0-9]{1,6})?Z$', 'c');

SELECT notice_type, 
       COUNT(*) AS occurrences 
FROM warn_import_normalized
GROUP BY notice_type 
ORDER BY occurrences DESC 
LIMIT 40;
-- Findings:
-- 13,717 records contain blank notice types.
-- Similar events are described using different labels.
-- For example, 'Layoff Permanent' and 'Layoff'.
-- The category 'State' is ambiguous and requires classification.
-- Standardize the categories while preserving the original values.

-- 3. 
-- Identify exact duplicates using SHA-256 fingerprints
-- generated from all source columns.

-- Generate a separate business-level fingerprint,
-- excluding the source ID and collection timestamp.

-- Use ROW_NUMBER() to retain only the first occurrence
-- of each exact matching record.

-- Count records with identical business information
-- using a window function.

-- Preserve potential business duplicates because they
-- may represent separate notices, amendments or updates.

-- Store the resulting records in a new staging table
-- without modifying the original dataset.
CREATE TABLE warn_notices_stage AS
SELECT retained.*,
       COUNT(*) OVER (PARTITION BY business_hash) AS business_match_count
FROM (
    SELECT ranked.*
    FROM (
        SELECT hashed.*,
               ROW_NUMBER() OVER (PARTITION BY full_hash ORDER BY raw_row_id) AS exact_rank
        FROM (
            SELECT r.*,
                   SHA2(CAST(JSON_ARRAY(id, state, company, company_canonical, company_dba, location, employees_affected, notice_date, effective_date, notice_type, first_seen) AS CHAR CHARACTER SET utf8mb4), 256) AS full_hash,
                   SHA2(CAST(JSON_ARRAY(state, company, company_canonical, company_dba, location, employees_affected, notice_date, effective_date, notice_type) AS CHAR CHARACTER SET utf8mb4), 256) AS business_hash
            FROM warn_import_normalized AS r
        ) AS hashed
    ) AS ranked
    WHERE exact_rank = 1
) AS retained;

-- Summarize the results of duplicate detection.
-- Calculate the number of exact duplicates removed
-- by comparing raw and staging table row counts.
-- Count records belonging to matching business groups.
-- Retain possible duplicates for further investigation.
SELECT (SELECT COUNT(*) FROM warn_notices_raw) - COUNT(*) AS exact_duplicates_removed,
       SUM(business_match_count > 1) AS possible_duplicate_rows
FROM warn_notices_stage;

-- Identify groups of potentially duplicate business records.
-- Group records using their business-level SHA-256 hash.
-- Display only groups containing more than one notice.
-- Sort groups by the number of matching notices.

-- Findings:
-- Several groups contain four identical business records.
-- Other groups contain three or fewer matching records.
-- Retain these records because they may represent
-- separate filings, amendments or updates.
SELECT business_hash, 
	   COUNT(*) AS matching_notices
FROM warn_notices_stage 
GROUP BY business_hash 
HAVING COUNT(*) > 1
ORDER BY matching_notices DESC, business_hash;

SELECT business_hash,
       id,
       company,
       state,
       location,
       employees_affected,
       notice_date,
       effective_date,
       notice_type,
       first_seen,
       business_match_count
FROM warn_notices_stage
WHERE business_match_count > 1
ORDER BY business_match_count DESC,
         business_hash,
         raw_row_id;
-- Findings:
-- Enterprise Holdings has four matching business records
-- in Edmond, Oklahoma, dated 2020-05-05.
-- Hostess Brands, Inc. also has four matching business
-- records in Arizona, dated 2012-05-04.

-- These records have different source IDs despite
-- containing identical business information.

-- Missing employee counts and effective dates make
-- it difficult to confirm whether they are true duplicates.

-- Decision:
-- Retain and flag potential duplicates to avoid
-- losing potentially valid records.

-- 4. Create a new table to store the final cleaned data.
-- Assign appropriate data types to each column.
-- Use a primary key to ensure unique notice IDs.
-- Use NOT NULL for mandatory fields.
-- Store standardized notice categories and notice periods.
-- Add flags to identify possible duplicates and text quality issues.
-- Create indexes to improve query performance during data analysis.
-- Use UTF-8 encoding to support special characters.
CREATE TABLE warn_notices_cleaned (
    id CHAR(16) PRIMARY KEY,
    state CHAR(2) NOT NULL,
    company TEXT,
    company_canonical TEXT,
    company_dba TEXT,
    location TEXT,
    employees_affected INT UNSIGNED,
    notice_date DATE,
    effective_date DATE,
    notice_type TEXT,
    first_seen_utc DATETIME(6) NOT NULL,
    notice_category VARCHAR(32) NOT NULL,
    notice_lead_days INT,
    possible_duplicate TINYINT UNSIGNED NOT NULL,
    company_text_issue TINYINT UNSIGNED NOT NULL,
    location_text_issue TINYINT UNSIGNED NOT NULL,
    notice_type_text_issue TINYINT UNSIGNED NOT NULL,
    INDEX idx_state_notice (state, notice_date),
    INDEX idx_notice_date (notice_date),
    INDEX idx_effective_date (effective_date),
    INDEX idx_category (notice_category)
) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;

-- Clean and transform the data from the staging table.
-- 1. Remove unnecessary whitespace.
-- 2. Detect invalid characters and encoding problems.
-- 3. Replace missing or unsuitable values with NULL.
-- 4. Convert employee counts into integers.
-- 5. Convert date and timestamp values.
-- 6. Standardize notice categories.
-- 7. Calculate the notice period in days.
-- 8. Flag possible duplicates and text quality issues.
-- 9. Insert the processed records into the cleaned table.

INSERT INTO warn_notices_cleaned
SELECT id, 
	   state, 
       company, 
       company_canonical, 
       company_dba, 
       location,
       employees_affected, 
       notice_date, 
       effective_date, 
       notice_type, 
       first_seen_utc,
       CASE
        WHEN notice_type IS NULL THEN 'Unknown'
        WHEN LOWER(notice_type) IN ('closing', 'closing *', 'closure', 'closure (cease operations)', 'closure not known at this time', 'closure permanent', 'closure temporary', 'closure type unknown', 'closure unknown at this time', 'company closure', 'facility closing', 'facility closure', 'permanent closure', 'plant closing', 'plant closure', 'plant unit closing', 'store closure', 'temporary closure') THEN 'Closure'
        WHEN LOWER(notice_type) IN ('downsize', 'large layoff - 10 or more workers', 'layoff', 'layoff *', 'layoff event', 'layoff not known at this time', 'layoff permanent', 'layoff temporary', 'layoff type unknown', 'layoff unknown at this time', 'layoff, permanent reduction', 'mass layoff', 'mass layoff - no recall', 'mass layoff - permanent', 'mass layoff- no recall', 'permanent layoff', 'permanent layoff / reduction in force', 'permanent layoffs', 'permanent reduction', 'plant layoff', 'reduction', 'reduction in force', 'temporary layoff', 'workforce reduction') THEN 'Layoff / reduction'
        WHEN LOWER(notice_type) IN ('closure, layoff', 'layoff, closure') THEN 'Mixed'
        WHEN LOWER(notice_type) IN ('amendment', 'amendment - additional employees', 'amendment - change in number', 'mass layoff (update)', 'plant closing (update)', 'update') THEN 'Amendment / update'
        ELSE 'Other / unclassified'
       END AS notice_category,
       DATEDIFF(effective_date, notice_date) AS notice_lead_days,
       possible_duplicate, 
       company_text_issue, 
       location_text_issue, 
       notice_type_text_issue
FROM (
    SELECT TRIM(id) AS id, UPPER(TRIM(state)) AS state,
           CASE WHEN (INSTR(company, CHAR(0)) > 0 OR REGEXP_LIKE(company, '[[:cntrl:]�]', 'c')) THEN NULL ELSE NULLIF(TRIM(company), '') END AS company,
           CASE WHEN (INSTR(company_canonical, CHAR(0)) > 0 OR REGEXP_LIKE(company_canonical, '[[:cntrl:]�]', 'c')) THEN NULL ELSE NULLIF(TRIM(company_canonical), '') END AS company_canonical,
           CASE WHEN (INSTR(company_dba, CHAR(0)) > 0 OR REGEXP_LIKE(company_dba, '[[:cntrl:]�]', 'c')) THEN NULL ELSE NULLIF(TRIM(company_dba), '') END AS company_dba,
           CASE WHEN (INSTR(location, CHAR(0)) > 0 OR REGEXP_LIKE(location, '[[:cntrl:]�]', 'c')) OR LOWER(location) LIKE '%dol rapid response coordinator%' OR LOWER(location) LIKE '%local workforce development board%' OR LOWER(location) LIKE '%event number:%' THEN NULL ELSE CASE WHEN (INSTR(location, CHAR(0)) > 0 OR REGEXP_LIKE(location, '[[:cntrl:]�]', 'c')) OR LOWER(TRIM(location)) IN ('', 'n/a', 'na', 'none', 'not available', 'null', 'unknown') THEN NULL ELSE NULLIF(TRIM(location), '') END END AS location,
           CASE WHEN REGEXP_LIKE(TRIM(employees_affected), '^[0-9]+$', 'c')
                THEN CAST(TRIM(employees_affected) AS UNSIGNED) END AS employees_affected,
           STR_TO_DATE(NULLIF(TRIM(notice_date), ''), '%Y-%m-%d') AS notice_date,
           STR_TO_DATE(NULLIF(TRIM(effective_date), ''), '%Y-%m-%d') AS effective_date,
           CASE WHEN (INSTR(notice_type, CHAR(0)) > 0 OR REGEXP_LIKE(notice_type, '[[:cntrl:]�]', 'c')) OR LOWER(TRIM(notice_type)) IN ('', 'n/a', 'na', 'none', 'not available', 'null', 'unknown') THEN NULL ELSE NULLIF(TRIM(notice_type), '') END AS notice_type,
           CASE WHEN INSTR(first_seen, '.') > 0
                THEN STR_TO_DATE(first_seen, '%Y-%m-%dT%H:%i:%s.%fZ')
                ELSE STR_TO_DATE(first_seen, '%Y-%m-%dT%H:%i:%sZ') END AS first_seen_utc,
           (business_match_count > 1) AS possible_duplicate,
           ((INSTR(company, CHAR(0)) > 0 OR REGEXP_LIKE(company, '[[:cntrl:]�]', 'c')) OR (INSTR(company_canonical, CHAR(0)) > 0 OR REGEXP_LIKE(company_canonical, '[[:cntrl:]�]', 'c')) OR (INSTR(company_dba, CHAR(0)) > 0 OR REGEXP_LIKE(company_dba, '[[:cntrl:]�]', 'c'))) AS company_text_issue,
           ((INSTR(location, CHAR(0)) > 0 OR REGEXP_LIKE(location, '[[:cntrl:]�]', 'c')) OR LOWER(location) LIKE '%dol rapid response coordinator%' OR LOWER(location) LIKE '%local workforce development board%' OR LOWER(location) LIKE '%event number:%') AS location_text_issue,
           (INSTR(notice_type, CHAR(0)) > 0 OR REGEXP_LIKE(notice_type, '[[:cntrl:]�]', 'c')) AS notice_type_text_issue
    FROM warn_notices_stage
) AS typed;
SHOW WARNINGS;

-- Checking
SELECT COUNT(*) AS cleaned_records,
       COUNT(DISTINCT id) AS unique_ids
FROM warn_notices_cleaned;


-- 5. Audit the result. Negative date gaps and zero counts are retained as reported.
SELECT COUNT(*) AS cleaned_rows,
       COUNT(DISTINCT id) AS unique_ids,
       SUM(employees_affected IS NULL) AS missing_affected,
       SUM(employees_affected = 0) AS zero_affected,
       SUM(notice_date IS NULL) AS missing_notice_dates,
       SUM(effective_date IS NULL) AS missing_effective_dates,
       SUM(location IS NULL) AS missing_locations,
       SUM(notice_type IS NULL) AS missing_notice_types,
       SUM(possible_duplicate) AS possible_duplicate_rows,
       SUM(company_text_issue) AS company_text_issue_rows,
       SUM(location_text_issue) AS location_text_issue_rows,
       SUM(notice_type_text_issue) AS notice_type_text_issue_rows,
       SUM(notice_lead_days < 0) AS negative_lead_days,
       SUM(employees_affected) AS sum_reported_affected
FROM warn_notices_cleaned;

SELECT notice_category, 
	COUNT(*) AS notices
FROM warn_notices_cleaned 
GROUP BY notice_category 
ORDER BY notices DESC;

SELECT MIN(notice_date), 
	   MAX(notice_date), 
       MIN(effective_date), 
       MAX(effective_date)
FROM warn_notices_cleaned;
-- Expected: 61,431 rows, 192 flagged possible duplicates, 2,632 unknown counts.
-- Export the full result without LIMIT (use MySQL CLI, not a capped GUI grid).
-- Run 02.Export_Cleaned_Data.sql to export the database-generated CSV.

SELECT * 
FROM warn_notices_cleaned 
ORDER BY id;

DROP TEMPORARY TABLE IF EXISTS warn_import_normalized;