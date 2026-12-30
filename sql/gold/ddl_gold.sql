
/*
=========================================================
Create Gold Layer Tables
=========================================================
Script Purpose:
    Create Dimension and Fact tables in the Gold Layer.

Tables:
    1. gold.dim_products
    2. gold.dim_customers
    3. gold.fact_sales
    4. gold.fact_events
=========================================================
*/

-- Create Gold Schema
IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'gold'
)
BEGIN
    EXEC('CREATE SCHEMA gold');
END;
GO


-- =============================================
-- 1. Create Dimension: gold.dim_products
-- =============================================

IF OBJECT_ID('gold.dim_products', 'U') IS NOT NULL
    DROP TABLE gold.dim_products;
GO

CREATE TABLE gold.dim_products (
    product_key INT,
    product_id NVARCHAR(50),
    product_name NVARCHAR(255),
    category NVARCHAR(100),
    sub_category NVARCHAR(100),
    cost DECIMAL(18,2)
);
GO


-- =============================================
-- 2. Create Dimension: gold.dim_customers
-- =============================================

IF OBJECT_ID('gold.dim_customers', 'U') IS NOT NULL
    DROP TABLE gold.dim_customers;
GO

CREATE TABLE gold.dim_customers (
    customer_key INT,
    customer_id NVARCHAR(50),
    full_name NVARCHAR(255),
    email NVARCHAR(255),
    gender NVARCHAR(50),
    city NVARCHAR(100),
    registration_date DATE,
    customer_segment NVARCHAR(100),
    last_update DATETIME2
);
GO


-- =============================================
-- 3. Create Fact: gold.fact_sales
-- =============================================

IF OBJECT_ID('gold.fact_sales', 'U') IS NOT NULL
    DROP TABLE gold.fact_sales;
GO

CREATE TABLE gold.fact_sales (
    invoice_id NVARCHAR(50),
    customer_key INT,
    product_key INT,
    quantity INT,
    unit_price DECIMAL(18,2),
    discount DECIMAL(18,2),
    order_date DATE,
    order_status NVARCHAR(50)
);
GO


-- =============================================
-- 4. Create Fact: gold.fact_events
-- =============================================

IF OBJECT_ID('gold.fact_events', 'U') IS NOT NULL
    DROP TABLE gold.fact_events;
GO

CREATE TABLE gold.fact_events (
    event_id NVARCHAR(50),
    customer_key INT,
    product_key INT,
    device_type NVARCHAR(100),
    os NVARCHAR(100),
    app_version NVARCHAR(50),
    rating INT,
    comment NVARCHAR(MAX),
    event_timestamp DATETIME2
);
GO
