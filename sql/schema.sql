-- PostgreSQL Schema & Data Import Script for UCI Online Retail (Cleaned Sales)
DROP TABLE IF EXISTS retail_sales;

CREATE TABLE retail_sales (
    invoice_no VARCHAR(20) NOT NULL,
    stock_code VARCHAR(20) NOT NULL,
    description TEXT,
    quantity INTEGER NOT NULL,
    invoice_date TIMESTAMP NOT NULL,
    unit_price NUMERIC(12, 2) NOT NULL,
    customer_id INTEGER,
    country VARCHAR(100) NOT NULL,
    revenue NUMERIC(14, 2) NOT NULL,
    year_month VARCHAR(7) NOT NULL,
    day_of_week VARCHAR(15) NOT NULL,
    hour SMALLINT NOT NULL,
    has_customer_id BOOLEAN NOT NULL,
    is_uk BOOLEAN NOT NULL,
    is_partial_month BOOLEAN NOT NULL
);

-- Load via psql from project root:
-- \copy retail_sales FROM 'data/processed/cleaned_retail.csv' WITH (FORMAT csv, HEADER true, NULL '');
