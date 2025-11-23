USE worldwide_trade_db;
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

-- -----------------------------------------------
-- --- TOTAL INSERTS: 73 ---
-- --- To get more, copy/paste the TARIFF ---
-- --- and TRADE FLOW blocks and change values. ---
-- -----------------------------------------------