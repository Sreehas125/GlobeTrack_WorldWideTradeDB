USE worldwide_trade_db;
DELIMITER $$

-- 1. PROCEDURE FOR THE PUBLIC 'Analyze' PAGE
DROP PROCEDURE IF EXISTS get_public_lookups $$
CREATE PROCEDURE get_public_lookups()
BEGIN
    -- Result 1: Countries
    SELECT country_id as id, name FROM country ORDER BY name;
    
    -- Result 2: Products
    SELECT hs_code as id, description as name, hs_code as hsCode FROM product ORDER BY description;
    
    -- Result 3: Years (from your actual trade data)
    SELECT DISTINCT year FROM trade_flow ORDER BY year DESC;
END $$

-- 2. PROCEDURE FOR THE ADMIN PAGES
DROP PROCEDURE IF EXISTS get_admin_lookups $$
CREATE PROCEDURE get_admin_lookups()
BEGIN
    -- Result 1: Countries
    SELECT country_id as id, name FROM country ORDER BY name;
    
    -- Result 2: Products
    SELECT hs_code as id, description as name, hs_code as hsCode FROM product ORDER BY description;
    
    -- Result 3: Trade Agreements
    SELECT agreement_id as id, name FROM trade_agreement ORDER BY name;
    
    -- Result 4: Years (from your actual tariff data)
    SELECT DISTINCT year FROM tariff ORDER BY year DESC;
END $$

DELIMITER ;