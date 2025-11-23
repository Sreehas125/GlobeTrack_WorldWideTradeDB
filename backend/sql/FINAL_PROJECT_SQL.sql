-- ===============================================
-- GLOBETRACK INSIGHT - COMPLETE SQL PACKAGE
-- Worldwide Trade Database System
-- ===============================================
-- This file contains all SQL artifacts used in the project:
-- 1. Database Creation & DDL (Tables)
-- 2. Sample Data Inserts
-- 3. Triggers (Validation & Audit)
-- 4. Functions (Calculation & Lookup)
-- 5. Stored Procedures (Admin CRUD & Analytics)
-- ===============================================

-- ===============================================
-- SECTION 1: DATABASE CREATION & DDL
-- ===============================================

/* 1. CREATE AND USE THE DATABASE */
CREATE DATABASE IF NOT EXISTS worldwide_trade_db;
USE worldwide_trade_db;

/* 2. CREATE PARENT TABLES (MAIN ENTITIES) */

CREATE TABLE COUNTRY (
    country_id INT PRIMARY KEY,
    iso_code VARCHAR(3) NOT NULL,
    name VARCHAR(255),
    income_grp VARCHAR(100),
    region VARCHAR(100),
    wb_code VARCHAR(10)
);

CREATE TABLE PRODUCT (
    hs_code VARCHAR(10) PRIMARY KEY,
    description TEXT,
    category VARCHAR(255),
    hs_level INT,
    unit_measure VARCHAR(50)
);

CREATE TABLE TRADE_AGREEMENT (
    agreement_id INT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    start_date DATE,
    end_date DATE
);

CREATE TABLE NON_TARIFF_MEASURE (
    ntm_id INT PRIMARY KEY,
    measure_type VARCHAR(255),
    description TEXT,
    start_date DATE,
    end_date DATE
);

/* 3. CREATE JOIN TABLES (FOR N:M RELATIONSHIPS) */

CREATE TABLE PARTICIPATE (
    country_id INT,
    agreement_id INT,
    status VARCHAR(50),
    PRIMARY KEY (country_id, agreement_id),
    FOREIGN KEY (country_id) REFERENCES COUNTRY(country_id),
    FOREIGN KEY (agreement_id) REFERENCES TRADE_AGREEMENT(agreement_id)
);

CREATE TABLE PRODUCT_MEASURE (
    hs_code VARCHAR(10),
    ntm_id INT,
    PRIMARY KEY (hs_code, ntm_id),
    FOREIGN KEY (hs_code) REFERENCES PRODUCT(hs_code),
    FOREIGN KEY (ntm_id) REFERENCES NON_TARIFF_MEASURE(ntm_id)
);

/* 4. CREATE CHILD TABLES (WITH 1:M RELATIONSHIPS) */

CREATE TABLE TARIFF (
    tariff_id INT PRIMARY KEY,
    tariff_rate DECIMAL(10, 4),
    tariff_type VARCHAR(100),
    year INT,
    currency VARCHAR(3),
    data_source VARCHAR(255),

    imposing_country_id INT,
    hs_code VARCHAR(10),
    agreement_id INT,

    FOREIGN KEY (imposing_country_id) REFERENCES COUNTRY(country_id),
    FOREIGN KEY (hs_code) REFERENCES PRODUCT(hs_code),
    FOREIGN KEY (agreement_id) REFERENCES TRADE_AGREEMENT(agreement_id)
);

CREATE TABLE TRADE_FLOW (
    flow_id INT PRIMARY KEY,
    flow_type VARCHAR(20),
    value_usd DECIMAL(20, 2),
    quantity DECIMAL(20, 2),
    weight_kg DECIMAL(20, 2),
    year INT,

    hs_code VARCHAR(10),
    exporting_country_id INT,
    importing_country_id INT,

    FOREIGN KEY (hs_code) REFERENCES PRODUCT(hs_code),
    FOREIGN KEY (exporting_country_id) REFERENCES COUNTRY(country_id),
    FOREIGN KEY (importing_country_id) REFERENCES COUNTRY(country_id)
);

-- ===============================================
-- SECTION 2: SAMPLE DATA INSERTS
-- ===============================================

-- -----------------------------------------------
-- --- 1. COUNTRY INSERTS (15 records) ---
-- -----------------------------------------------
INSERT INTO country (country_id, iso_code, name, region) VALUES
(1, 'US', 'United States', 'North America'),
(2, 'CN', 'China', 'Asia'),
(3, 'JP', 'Japan', 'Asia'),
(4, 'DE', 'Germany', 'Europe'),
(5, 'IN', 'India', 'Asia'),
(6, 'BR', 'Brazil', 'South America'),
(7, 'GB', 'United Kingdom', 'Europe'),
(8, 'AU', 'Australia', 'Oceania'),
(9, 'CA', 'Canada', 'North America'),
(10, 'MX', 'Mexico', 'North America'),
(11, 'SA', 'Saudi Arabia', 'Asia'),
(12, 'ZA', 'South Africa', 'Africa'),
(13, 'FR', 'France', 'Europe'),
(14, 'KR', 'South Korea', 'Asia'),
(15, 'RU', 'Russia', 'Europe/Asia');

-- -----------------------------------------------
-- --- 2. PRODUCT INSERTS (15 records) ---
-- -----------------------------------------------
INSERT INTO product (hs_code, description, category, hs_level, unit_measure) VALUES
('1006', 'Rice', 'Agriculture', 4, 'kg'),
('2709', 'Crude Petroleum Oil', 'Energy', 4, 'barrel'),
('8703', 'Motor Cars', 'Automotive', 4, 'unit'),
('8517', 'Smartphones', 'Technology', 4, 'unit'),
('3004', 'Medication', 'Healthcare', 4, 'kg'),
('7108', 'Gold', 'Precious Metals', 4, 'kg'),
('2710', 'Refined Petroleum', 'Energy', 4, 'barrel'),
('8471', 'Laptops', 'Technology', 4, 'unit'),
('0901', 'Coffee', 'Agriculture', 4, 'kg'),
('9006', 'Cameras', 'Technology', 4, 'unit'),
('8708', 'Vehicle Parts', 'Automotive', 4, 'kg'),
('0805', 'Oranges', 'Agriculture', 4, 'kg'),
('2601', 'Iron Ore', 'Materials', 4, 'ton'),
('8542', 'Integrated Circuits', 'Electronics', 4, 'unit'),
('0303', 'Frozen Fish', 'Agriculture', 4, 'kg');

-- -----------------------------------------------
-- --- 3. TRADE AGREEMENT INSERTS (3 records) ---
-- -----------------------------------------------
INSERT INTO trade_agreement (agreement_id, name, description, start_date) VALUES
(1, 'USMCA', 'United States-Mexico-Canada Agreement', '2020-07-01'),
(2, 'EU', 'European Union Single Market', '1993-01-01'),
(3, 'ASEAN', 'Association of Southeast Asian Nations', '1967-08-08');

-- -----------------------------------------------
-- --- 4. TARIFF INSERTS (20 records) ---
-- -----------------------------------------------
INSERT INTO tariff (imposing_country_id, hs_code, tariff_rate, tariff_type, year, currency, agreement_id) VALUES
(1, '8703', 2.5, 'Ad-Valorem', 2023, 'USD', 1),
(2, '8703', 15.0, 'Ad-Valorem', 2023, 'CNY', NULL),
(4, '8703', 0.0, 'Ad-Valorem', 2023, 'EUR', 2),
(1, '1006', 1.4, 'Ad-Valorem', 2023, 'USD', NULL),
(5, '1006', 60.0, 'Ad-Valorem', 2023, 'INR', NULL),
(2, '8517', 0.0, 'Ad-Valorem', 2023, 'CNY', NULL),
(1, '8517', 0.0, 'Ad-Valorem', 2023, 'USD', NULL),
(4, '8517', 0.0, 'Ad-Valorem', 2023, 'EUR', 2),
(13, '8517', 0.0, 'Ad-Valorem', 2023, 'EUR', 2),
(11, '2709', 5.0, 'Ad-Valorem', 2022, 'SAR', NULL),
(1, '2709', 0.5, 'Specific', 2022, 'USD', NULL),
(2, '2709', 0.0, 'Ad-Valorem', 2022, 'CNY', NULL),
(5, '8471', 0.0, 'Ad-Valorem', 2023, 'INR', NULL),
(14, '8471', 0.0, 'Ad-Valorem', 2023, 'KRW', NULL),
(9, '0901', 0.0, 'Ad-Valorem', 2023, 'CAD', 1),
(1, '0901', 0.0, 'Ad-Valorem', 2023, 'USD', NULL),
(6, '0901', 10.0, 'Ad-Valorem', 2023, 'BRL', NULL),
(1, '0805', 0.8, 'Specific', 2022, 'USD', NULL),
(12, '0805', 12.0, 'Ad-Valorem', 2022, 'ZAR', NULL),
(8, '2601', 0.0, 'Ad-Valorem', 2023, 'AUD', NULL);

-- -----------------------------------------------
-- --- 5. TRADE FLOW INSERTS (20 records) ---
-- -----------------------------------------------
INSERT INTO trade_flow (flow_type, exporting_country_id, importing_country_id, hs_code, value_usd, quantity, year) VALUES
('Export', 2, 1, '8517', 50000000000, 100000000, 2023),
('Import', 1, 2, '8517', 50000000000, 100000000, 2023),
('Export', 3, 1, '8703', 30000000000, 1500000, 2023),
('Import', 1, 3, '8703', 30000000000, 1500000, 2023),
('Export', 11, 2, '2709', 80000000000, 1000000000, 2022),
('Import', 2, 11, '2709', 80000000000, 1000000000, 2022),
('Export', 11, 5, '2709', 45000000000, 600000000, 2022),
('Import', 5, 11, '2709', 45000000000, 600000000, 2022),
('Export', 5, 1, '1006', 2000000000, 500000000, 2023),
('Export', 6, 2, '0901', 5000000000, 100000000, 2023),
('Export', 1, 9, '8708', 12000000000, 50000000, 2023),
('Import', 9, 1, '8708', 12000000000, 50000000, 2023),
('Export', 8, 2, '2601', 60000000000, 800000000, 2023),
('Import', 2, 8, '2601', 60000000000, 800000000, 2023),
('Export', 4, 1, '3004', 25000000000, 10000000, 2023),
('Import', 1, 4, '3004', 25000000000, 10000000, 2023),
('Export', 14, 2, '8542', 70000000000, 500000000, 2023),
('Import', 2, 14, '8542', 70000000000, 500000000, 2023),
('Export', 2, 1, '8471', 40000000000, 80000000, 2023),
('Import', 1, 2, '8471', 40000000000, 80000000, 2023);

-- ===============================================
-- SECTION 3: TRIGGERS (VALIDATION & AUDIT)
-- ===============================================

-- Create audit table for tariff changes
CREATE TABLE IF NOT EXISTS tariff_audit (
  audit_id INT AUTO_INCREMENT PRIMARY KEY,
  tariff_id INT,
  old_rate DECIMAL(10,4),
  new_rate DECIMAL(10,4),
  action_type VARCHAR(10),
  changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

DELIMITER $$

-- Trigger 1: Validate tariff rate before insert
DROP TRIGGER IF EXISTS trg_validate_tariff_rate $$
CREATE TRIGGER trg_validate_tariff_rate
BEFORE INSERT ON tariff FOR EACH ROW
BEGIN
  IF NEW.tariff_rate < 0 OR NEW.tariff_rate > 1000 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Tariff rate out of range';
  END IF;
END $$

-- Trigger 2: Audit trail for tariff inserts
DROP TRIGGER IF EXISTS trg_tariff_insert_audit $$
CREATE TRIGGER trg_tariff_insert_audit
AFTER INSERT ON tariff FOR EACH ROW
BEGIN
  INSERT INTO tariff_audit(tariff_id, new_rate, action_type)
  VALUES (NEW.tariff_id, NEW.tariff_rate, 'INSERT');
END $$

-- Trigger 3: Audit trail for tariff updates
DROP TRIGGER IF EXISTS trg_tariff_update_audit $$
CREATE TRIGGER trg_tariff_update_audit
AFTER UPDATE ON tariff FOR EACH ROW
BEGIN
  INSERT INTO tariff_audit(tariff_id, old_rate, new_rate, action_type)
  VALUES (NEW.tariff_id, OLD.tariff_rate, NEW.tariff_rate, 'UPDATE');
END $$

-- Trigger 4: Prevent deletion of countries referenced in tariffs or trade flows
DROP TRIGGER IF EXISTS trg_prevent_country_delete $$
CREATE TRIGGER trg_prevent_country_delete
BEFORE DELETE ON country FOR EACH ROW
BEGIN
  DECLARE v_exists INT;
  SELECT COUNT(*) INTO v_exists FROM tariff WHERE imposing_country_id = OLD.country_id;
  IF v_exists > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot delete country referenced in tariff table';
  END IF;

  SELECT COUNT(*) INTO v_exists FROM trade_flow WHERE exporting_country_id = OLD.country_id OR importing_country_id = OLD.country_id;
  IF v_exists > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Cannot delete country referenced in trade flow table';
  END IF;
END $$

DELIMITER ;

-- ===============================================
-- SECTION 4: FUNCTIONS (CALCULATIONS)
-- ===============================================

DELIMITER $$

-- Function 1: Calculate import tariff rate
DROP FUNCTION IF EXISTS fn_import_rate $$
CREATE FUNCTION fn_import_rate(
    exporting_country_id INT,
    importing_country_id INT,
    product_code VARCHAR(10),
    p_year INT
)
RETURNS DECIMAL(10,4)
DETERMINISTIC
BEGIN
    DECLARE v_rate DECIMAL(10,4);
    SELECT COALESCE((
        SELECT tariff_rate
        FROM tariff
        WHERE imposing_country_id = importing_country_id
          AND hs_code = product_code
          AND (year <= p_year OR p_year IS NULL)
        ORDER BY year DESC
        LIMIT 1
    ), 0.0) INTO v_rate;
    RETURN v_rate;
END $$

-- Function 2: Calculate export tariff rate
DROP FUNCTION IF EXISTS fn_export_rate $$
CREATE FUNCTION fn_export_rate(
    exporting_country_id INT,
    importing_country_id INT,
    product_code VARCHAR(10),
    p_year INT
)
RETURNS DECIMAL(10,4)
DETERMINISTIC
BEGIN
    DECLARE v_rate DECIMAL(10,4);
    SELECT COALESCE((
        SELECT tariff_rate
        FROM tariff
        WHERE imposing_country_id = exporting_country_id
          AND hs_code = product_code
          AND (year <= p_year OR p_year IS NULL)
        ORDER BY year DESC
        LIMIT 1
    ), 0.0) INTO v_rate;
    RETURN v_rate;
END $$

-- Function 3: Calculate average tariff rate
DROP FUNCTION IF EXISTS fn_avg_tariff_rate $$
CREATE FUNCTION fn_avg_tariff_rate(
    exporting_country_id INT,
    importing_country_id INT,
    product_code VARCHAR(10),
    p_year INT
)
RETURNS DECIMAL(10,4)
DETERMINISTIC
BEGIN
    DECLARE v_import DECIMAL(10,4);
    DECLARE v_export DECIMAL(10,4);
    SET v_import = fn_import_rate(exporting_country_id, importing_country_id, product_code, p_year);
    SET v_export = fn_export_rate(exporting_country_id, importing_country_id, product_code, p_year);
    RETURN ROUND((v_import + v_export) / 2, 4);
END $$

-- Function 4: Calculate total trade value
DROP FUNCTION IF EXISTS fn_total_trade_value $$
CREATE FUNCTION fn_total_trade_value(
    exporting_country_id INT,
    importing_country_id INT,
    product_code VARCHAR(10),
    p_year INT
)
RETURNS DECIMAL(20,2)
DETERMINISTIC
BEGIN
    DECLARE v_total DECIMAL(20,2);
    SELECT COALESCE(SUM(value_usd), 0.0)
    INTO v_total
    FROM trade_flow
    WHERE (exporting_country_id = exporting_country_id OR exporting_country_id IS NULL)
      AND (importing_country_id = importing_country_id OR importing_country_id IS NULL)
      AND (hs_code = product_code OR product_code IS NULL)
      AND (year = p_year OR p_year IS NULL);
    RETURN v_total;
END $$

DELIMITER ;

-- ===============================================
-- SECTION 5: STORED PROCEDURES
-- ===============================================

DELIMITER $$

-- -----------------------------------------------
-- A. ANALYTICS PROCEDURES (PUBLIC FACING)
-- -----------------------------------------------

-- Procedure: Get tariff summary with calculations
DROP PROCEDURE IF EXISTS get_tariff_summary $$
CREATE PROCEDURE get_tariff_summary(
    IN exporting_country_id INT,
    IN importing_country_id INT,
    IN product_code VARCHAR(10),
    IN p_year INT
)
BEGIN
    SELECT
        ce.name AS exporter,
        ci.name AS importer,
        p.description AS product,
        p_year AS year,
        fn_import_rate(exporting_country_id, importing_country_id, product_code, p_year) AS import_rate,
        fn_export_rate(exporting_country_id, importing_country_id, product_code, p_year) AS export_rate,
        fn_avg_tariff_rate(exporting_country_id, importing_country_id, product_code, p_year) AS avg_tariff_rate,
        fn_total_trade_value(exporting_country_id, importing_country_id, product_code, p_year) AS total_trade_value
    FROM country ce, country ci, product p
    WHERE ce.country_id = exporting_country_id
      AND ci.country_id = importing_country_id
      AND p.hs_code = product_code;
END $$

-- Procedure: Get top trade records (with JOIN and aggregate)
DROP PROCEDURE IF EXISTS get_top_trades $$
CREATE PROCEDURE get_top_trades(
    IN exporter_id INT,
    IN importer_id INT,
    IN product_code VARCHAR(10),
    IN p_year INT,
    IN p_limit INT
)
BEGIN
    SELECT
        ce.name AS exporter,
        ci.name AS importer,
        p.description AS product,
        SUM(tf.value_usd) AS total_trade_value,
        p.hs_code,
        tf.year
    FROM trade_flow tf
    JOIN country ce ON tf.exporting_country_id = ce.country_id
    JOIN country ci ON tf.importing_country_id = ci.country_id
    JOIN product p ON tf.hs_code = p.hs_code
    WHERE (tf.exporting_country_id = exporter_id OR exporter_id IS NULL)
      AND (tf.importing_country_id = importer_id OR importer_id IS NULL)
      AND (tf.hs_code = product_code OR product_code IS NULL)
      AND (tf.year = p_year OR p_year IS NULL)
    GROUP BY ce.name, ci.name, p.description, p.hs_code, tf.year
    ORDER BY total_trade_value DESC
    LIMIT p_limit;
END $$

-- Procedure: Get public lookup data (nested result sets)
DROP PROCEDURE IF EXISTS get_public_lookups $$
CREATE PROCEDURE get_public_lookups()
BEGIN
    -- Result 1: Countries
    SELECT country_id as id, name FROM country ORDER BY name;
    
    -- Result 2: Products
    SELECT hs_code as id, description as name, hs_code as hsCode FROM product ORDER BY description;
    
    -- Result 3: Years
    SELECT DISTINCT year FROM trade_flow ORDER BY year DESC;
END $$

-- -----------------------------------------------
-- B. ADMIN CRUD PROCEDURES
-- -----------------------------------------------

-- COUNTRY MANAGEMENT
DROP PROCEDURE IF EXISTS get_all_countries $$
CREATE PROCEDURE get_all_countries()
BEGIN
    SELECT country_id as id, iso_code as isoCode, name, region 
    FROM country 
    ORDER BY name;
END $$

DROP PROCEDURE IF EXISTS add_country $$
CREATE PROCEDURE add_country(
    IN p_country_id INT,
    IN p_name VARCHAR(255),
    IN p_iso_code VARCHAR(5),
    IN p_region VARCHAR(100)
)
BEGIN
    IF p_country_id IS NULL THEN
        INSERT INTO country (name, iso_code, region)
        VALUES (p_name, p_iso_code, p_region);
    ELSE
        INSERT INTO country (country_id, name, iso_code, region)
        VALUES (p_country_id, p_name, p_iso_code, p_region);
    END IF;
END $$

DROP PROCEDURE IF EXISTS update_country $$
CREATE PROCEDURE update_country(
    IN p_country_id INT,
    IN p_name VARCHAR(255),
    IN p_iso_code VARCHAR(5),
    IN p_region VARCHAR(100)
)
BEGIN
    UPDATE country
    SET name = p_name, iso_code = p_iso_code, region = p_region
    WHERE country_id = p_country_id;
END $$

DROP PROCEDURE IF EXISTS delete_country $$
CREATE PROCEDURE delete_country(
    IN p_country_id INT
)
BEGIN
    DELETE FROM country
    WHERE country_id = p_country_id;
END $$

-- PRODUCT MANAGEMENT
DROP PROCEDURE IF EXISTS get_all_products $$
CREATE PROCEDURE get_all_products()
BEGIN
    SELECT 
        hs_code as id, 
        hs_code as hsCode, 
        description as name, 
        category, 
        hs_level as hsLevel, 
        unit_measure as unitMeasure 
    FROM product 
    ORDER BY description;
END $$

DROP PROCEDURE IF EXISTS add_product $$
CREATE PROCEDURE add_product(
    IN p_hs_code VARCHAR(10),
    IN p_name VARCHAR(255),
    IN p_category VARCHAR(100),
    IN p_hs_level INT,
    IN p_unit_measure VARCHAR(20)
)
BEGIN
    INSERT INTO product (hs_code, description, category, hs_level, unit_measure)
    VALUES (p_hs_code, p_name, p_category, p_hs_level, p_unit_measure);
END $$

DROP PROCEDURE IF EXISTS update_product $$
CREATE PROCEDURE update_product(
    IN p_hs_code VARCHAR(10),
    IN p_name VARCHAR(255),
    IN p_category VARCHAR(100),
    IN p_hs_level INT,
    IN p_unit_measure VARCHAR(20)
)
BEGIN
    UPDATE product
    SET 
        description = p_name,
        category = p_category,
        hs_level = p_hs_level,
        unit_measure = p_unit_measure
    WHERE hs_code = p_hs_code;
END $$

DROP PROCEDURE IF EXISTS delete_product $$
CREATE PROCEDURE delete_product(
    IN p_hs_code VARCHAR(10)
)
BEGIN
    DELETE FROM product
    WHERE hs_code = p_hs_code;
END $$

-- TARIFF MANAGEMENT
DROP PROCEDURE IF EXISTS get_all_tariffs $$
CREATE PROCEDURE get_all_tariffs()
BEGIN
    SELECT 
        t.tariff_id as id,
        t.imposing_country_id as countryId,
        c.name as countryName,
        t.hs_code as productId,
        p.description as productName,
        t.tariff_rate as rate,
        t.tariff_type as type,
        t.year,
        t.currency,
        t.agreement_id as agreementId
    FROM tariff t
    JOIN country c ON t.imposing_country_id = c.country_id
    JOIN product p ON t.hs_code = p.hs_code
    ORDER BY c.name, p.description;
END $$

DROP PROCEDURE IF EXISTS add_tariff $$
CREATE PROCEDURE add_tariff(
    IN p_country_id INT,
    IN p_product_id VARCHAR(10),
    IN p_rate DECIMAL(10, 4),
    IN p_type VARCHAR(20),
    IN p_year INT,
    IN p_currency VARCHAR(5),
    IN p_agreement_id VARCHAR(10)
)
BEGIN
    INSERT INTO tariff (imposing_country_id, hs_code, tariff_rate, tariff_type, year, currency, agreement_id)
    VALUES (
        p_country_id, 
        p_product_id, 
        p_rate, 
        p_type, 
        p_year, 
        p_currency, 
        NULLIF(p_agreement_id, '')
    );
END $$

DROP PROCEDURE IF EXISTS update_tariff $$
CREATE PROCEDURE update_tariff(
    IN p_tariff_id INT,
    IN p_country_id INT,
    IN p_product_id VARCHAR(10),
    IN p_rate DECIMAL(10, 4),
    IN p_type VARCHAR(20),
    IN p_year INT,
    IN p_currency VARCHAR(5),
    IN p_agreement_id VARCHAR(10)
)
BEGIN
    UPDATE tariff
    SET 
        imposing_country_id = p_country_id,
        hs_code = p_product_id,
        tariff_rate = p_rate,
        tariff_type = p_type,
        year = p_year,
        currency = p_currency,
        agreement_id = NULLIF(p_agreement_id, '')
    WHERE tariff_id = p_tariff_id;
END $$

DROP PROCEDURE IF EXISTS delete_tariff $$
CREATE PROCEDURE delete_tariff(
    IN p_tariff_id INT
)
BEGIN
    DELETE FROM tariff
    WHERE tariff_id = p_tariff_id;
END $$

-- TRADE FLOW MANAGEMENT
DROP PROCEDURE IF EXISTS get_all_trade_flows $$
CREATE PROCEDURE get_all_trade_flows()
BEGIN
    SELECT 
        tf.flow_id as id,
        tf.flow_type as type,
        tf.exporting_country_id as exportingCountryId,
        c_exp.name as exportingCountryName,
        tf.importing_country_id as importingCountryId,
        c_imp.name as importingCountryName,
        tf.hs_code as productId,
        p.description as productName,
        tf.value_usd as valueUSD,
        tf.quantity,
        tf.year
    FROM trade_flow tf
    JOIN country c_exp ON tf.exporting_country_id = c_exp.country_id
    JOIN country c_imp ON tf.importing_country_id = c_imp.country_id
    JOIN product p ON tf.hs_code = p.hs_code
    ORDER BY tf.year DESC, tf.value_usd DESC;
END $$

DROP PROCEDURE IF EXISTS add_trade_flow $$
CREATE PROCEDURE add_trade_flow(
    IN p_type VARCHAR(10),
    IN p_exporting_country_id INT,
    IN p_importing_country_id INT,
    IN p_product_id VARCHAR(10),
    IN p_value_usd DECIMAL(20, 2),
    IN p_quantity DECIMAL(20, 2),
    IN p_year INT
)
BEGIN
    INSERT INTO trade_flow (flow_type, exporting_country_id, importing_country_id, hs_code, value_usd, quantity, year)
    VALUES (
        p_type, 
        p_exporting_country_id, 
        p_importing_country_id, 
        p_product_id, 
        p_value_usd, 
        p_quantity, 
        p_year
    );
END $$

DROP PROCEDURE IF EXISTS update_trade_flow $$
CREATE PROCEDURE update_trade_flow(
    IN p_trade_flow_id INT,
    IN p_type VARCHAR(10),
    IN p_exporting_country_id INT,
    IN p_importing_country_id INT,
    IN p_product_id VARCHAR(10),
    IN p_value_usd DECIMAL(20, 2),
    IN p_quantity DECIMAL(20, 2),
    IN p_year INT
)
BEGIN
    UPDATE trade_flow
    SET 
        flow_type = p_type,
        exporting_country_id = p_exporting_country_id,
        importing_country_id = p_importing_country_id,
        hs_code = p_product_id,
        value_usd = p_value_usd,
        quantity = p_quantity,
        year = p_year
    WHERE flow_id = p_trade_flow_id;
END $$

DROP PROCEDURE IF EXISTS delete_trade_flow $$
CREATE PROCEDURE delete_trade_flow(
    IN p_trade_flow_id INT
)
BEGIN
    DELETE FROM trade_flow
    WHERE flow_id = p_trade_flow_id;
END $$

-- -----------------------------------------------
-- C. ADMIN LOOKUP & DASHBOARD PROCEDURES
-- -----------------------------------------------

DROP PROCEDURE IF EXISTS get_admin_lookups $$
CREATE PROCEDURE get_admin_lookups()
BEGIN
    -- Result 1: Countries
    SELECT country_id as id, name FROM country ORDER BY name;
    
    -- Result 2: Products
    SELECT hs_code as id, description as name, hs_code as hsCode FROM product ORDER BY description;
    
    -- Result 3: Trade Agreements
    SELECT agreement_id as id, name FROM trade_agreement ORDER BY name;
    
    -- Result 4: Years
    SELECT DISTINCT year FROM tariff ORDER BY year DESC;
END $$

DROP PROCEDURE IF EXISTS get_countries_list $$
CREATE PROCEDURE get_countries_list()
BEGIN
    SELECT country_id as id, name FROM country ORDER BY name;
END $$

DROP PROCEDURE IF EXISTS get_products_list $$
CREATE PROCEDURE get_products_list()
BEGIN
    SELECT hs_code as id, description as name, hs_code as hsCode FROM product ORDER BY description;
END $$

DROP PROCEDURE IF EXISTS get_dashboard_kpis $$
CREATE PROCEDURE get_dashboard_kpis()
BEGIN
    SELECT 
        (SELECT COUNT(*) FROM country) AS totalCountries,
        (SELECT COUNT(*) FROM trade_flow) AS totalTradeRecords;
END $$

DROP PROCEDURE IF EXISTS get_audit_logs $$
CREATE PROCEDURE get_audit_logs()
BEGIN
    SELECT 
        audit_id as id,
        tariff_id,
        old_rate,
        new_rate,
        action_type as action,
        changed_at as timestamp
    FROM tariff_audit
    ORDER BY changed_at DESC;
END $$

DELIMITER ;

-- ===============================================
-- END OF SQL PACKAGE
-- ===============================================
