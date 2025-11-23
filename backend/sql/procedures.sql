USE worldwide_trade_db;
DELIMITER $$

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

DELIMITER ;
