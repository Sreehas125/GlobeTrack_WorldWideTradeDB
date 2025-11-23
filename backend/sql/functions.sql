USE worldwide_trade_db;
DELIMITER $$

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
