CREATE OR ALTER PROCEDURE gold.proc_load_gold
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- =====================================
        -- 1. Truncate Gold Tables
        -- =====================================

        TRUNCATE TABLE gold.fact_sales;
        TRUNCATE TABLE gold.fact_events;

        TRUNCATE TABLE gold.dim_products;
        TRUNCATE TABLE gold.dim_customers;


        -- =====================================
        -- 2. Load dim_products
        -- =====================================

        INSERT INTO gold.dim_products (
            product_key,
            product_id,
            product_name,
            category,
            sub_category,
            cost
        )
        SELECT
            ROW_NUMBER() OVER (ORDER BY Product_ID),
            Product_ID,
            Product_Name,
            Category,
            Sub_Category,
            Cost_Price
        FROM silver.erp_products;


        -- =====================================
        -- 3. Load dim_customers
        -- =====================================

        INSERT INTO gold.dim_customers (
            customer_key,
            customer_id,
            full_name,
            email,
            gender,
            city,
            registration_date,
            customer_segment,
            last_update
        )
        SELECT
            ROW_NUMBER() OVER (ORDER BY Customer_ID),
            Customer_ID,
            Full_Name,
            Email,
            Gender,
            City,
            Registration_Date,
            Customer_Segment,
            Last_Updated
        FROM silver.crm_customers;


        -- =====================================
        -- 4. Load fact_sales
        -- =====================================

        INSERT INTO gold.fact_sales (
            invoice_id,
            customer_key,
            product_key,
            quantity,
            unit_price,
            discount,
            order_date,
            order_status
        )
        SELECT
            t.Invoice_ID,
            c.customer_key,
            p.product_key,
            t.Quantity,
            t.Unit_Price,
            t.Discount,
            t.Order_Date,
            t.Order_Status
        FROM silver.erp_total_sales AS t
        LEFT JOIN gold.dim_customers AS c
            ON t.Customer_ID = c.customer_id
        LEFT JOIN gold.dim_products AS p
            ON t.Product_ID = p.product_id;


        -- =====================================
        -- 5. Load fact_events
        -- =====================================

        INSERT INTO gold.fact_events (
            event_id,
            customer_key,
            product_key,
            device_type,
            os,
            app_version,
            rating,
            comment,
            event_timestamp
        )
        SELECT
            t.event_id,
            c.customer_key,
            p.product_key,
            t.device_type,
            t.os,
            t.app_version,
            t.rating,
            t.comment,
            t.event_timestamp
        FROM silver.web_events AS t
        LEFT JOIN gold.dim_customers AS c
            ON t.Customer_ID = c.customer_id
        LEFT JOIN gold.dim_products AS p
            ON t.Product_ID = p.product_id;


        COMMIT TRANSACTION;

    END TRY

    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;

    END CATCH
END;