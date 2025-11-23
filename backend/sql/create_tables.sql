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
