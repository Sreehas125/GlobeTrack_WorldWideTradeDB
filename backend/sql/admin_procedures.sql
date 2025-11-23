USE worldwide_trade_db;

DELIMITER $$

-- -----------------------------------------------
-- --- COUNTRY MANAGEMENT (FIXED) ---
-- -----------------------------------------------
DROP PROCEDURE IF EXISTS get_all_countries $$
CREATE PROCEDURE get_all_countries()
BEGIN
    -- Aliases iso_code to isoCode for the frontend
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
    -- If p_country_id is NULL, let the DB auto-assign the PK. Otherwise insert with provided ID.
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

-- -----------------------------------------------
-- --- PRODUCT MANAGEMENT (FIXED) ---
-- -----------------------------------------------
DROP PROCEDURE IF EXISTS get_all_products $$
CREATE PROCEDURE get_all_products()
BEGIN
    -- Aliases hs_code to id AND hsCode, description to name, etc.
    -- This matches the frontend's <Product> interface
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
    IN p_name VARCHAR(255), -- This is 'description' in the table
    IN p_category VARCHAR(100),
    IN p_hs_level INT,
    IN p_unit_measure VARCHAR(20)
)
BEGIN
    -- Maps p_name to the 'description' column
    INSERT INTO product (hs_code, description, category, hs_level, unit_measure)
    VALUES (p_hs_code, p_name, p_category, p_hs_level, p_unit_measure);
END $$

DROP PROCEDURE IF EXISTS update_product $$
CREATE PROCEDURE update_product(
    IN p_hs_code VARCHAR(10), -- The PK is the hs_code (string)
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
    IN p_hs_code VARCHAR(10) -- The PK is the hs_code (string)
)
BEGIN
    DELETE FROM product
    WHERE hs_code = p_hs_code;
END $$

-- -----------------------------------------------
-- --- TARIFF MANAGEMENT (FIXED) ---
-- -----------------------------------------------
DROP PROCEDURE IF EXISTS get_all_tariffs $$
CREATE PROCEDURE get_all_tariffs()
BEGIN
    -- Aliases all snake_case columns to camelCase for the frontend
    SELECT 
        t.tariff_id as id,
        t.imposing_country_id as countryId,
        c.name as countryName,
        t.hs_code as productId, -- Using hs_code as the 'productId'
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
    IN p_product_id VARCHAR(10), -- This is hs_code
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
    IN p_product_id VARCHAR(10), -- This is hs_code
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

-- -----------------------------------------------
-- --- TRADE FLOW MANAGEMENT (FIXED) ---
-- -----------------------------------------------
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
    IN p_product_id VARCHAR(10), -- This is hs_code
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
    IN p_product_id VARCHAR(10), -- This is hs_code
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
-- --- LOOKUPS & DASHBOARD (FIXED) ---
-- -----------------------------------------------
DROP PROCEDURE IF EXISTS get_countries_list $$
CREATE PROCEDURE get_countries_list()
BEGIN
    SELECT country_id as id, name FROM country ORDER BY name;
END $$

DROP PROCEDURE IF EXISTS get_products_list $$
CREATE PROCEDURE get_products_list()
BEGIN
    -- Use hs_code as the id and description as the name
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