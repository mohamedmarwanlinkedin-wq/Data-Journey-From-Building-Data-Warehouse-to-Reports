
CREATE OR ALTER PROCEDURE silver.load_silver
AS
BEGIN
    BEGIN TRY

        TRUNCATE TABLE silver.erp_total_sales;

        WITH CombinedSales AS (

            SELECT *
            FROM silver.erp_sales_historical

            UNION ALL

            SELECT *
            FROM silver.erp_sales_incremental_2026

        ),

        CleanedSales AS (

            SELECT
                TRIM(Invoice_ID) AS Invoice_ID,

                COALESCE(
                    TRY_CONVERT(DATE, TRIM(Order_Date), 23),
                    TRY_CONVERT(DATE, TRIM(Order_Date), 103),
                    TRY_CONVERT(DATE, TRIM(Order_Date), 105)
                ) AS Order_Date,

                TRIM(Customer_ID) AS Customer_ID,
                TRIM(Product_ID) AS Product_ID,

                TRY_CAST(TRIM(Quantity) AS INT) AS Quantity,

                ROUND(
                    TRY_CAST(
                        TRIM(REPLACE(Unit_Price, '$', ''))
                        AS DECIMAL(18, 4)
                    ), 2
                ) AS Unit_Price,

                ROUND(
                    TRY_CAST(
                        TRIM(REPLACE(Discount, '$', ''))
                        AS DECIMAL(18, 4)
                    ), 2
                ) AS Discount,

                TRIM(Order_Status) AS Order_Status,
                dwh_creat_date

            FROM CombinedSales

            WHERE COALESCE(
                TRY_CONVERT(DATE, TRIM(Order_Date), 23),
                TRY_CONVERT(DATE, TRIM(Order_Date), 103),
                TRY_CONVERT(DATE, TRIM(Order_Date), 105)
            ) IS NOT NULL

            AND TRIM(Customer_ID) LIKE 'CUST-%'
            AND TRIM(Product_ID) LIKE 'PRD-%'
            AND TRY_CAST(TRIM(Quantity) AS INT) > 0

            AND TRY_CAST(
                TRIM(REPLACE(Unit_Price, '$', ''))
                AS DECIMAL(18, 4)
            ) > 0

            AND TRY_CAST(
                TRIM(REPLACE(Discount, '$', ''))
                AS DECIMAL(18, 4)
            ) >= 0

        ),

        DeduplicatedSales AS (

            SELECT
                *,
                ROW_NUMBER() OVER (
                    PARTITION BY Invoice_ID
                    ORDER BY dwh_creat_date DESC
                ) AS rn

            FROM CleanedSales

        )

        INSERT INTO silver.erp_total_sales (
            Invoice_ID,
            Order_Date,
            Customer_ID,
            Product_ID,
            Quantity,
            Unit_Price,
            Discount,
            Order_Status,
            dwh_creat_date
        )

        SELECT
            Invoice_ID,
            Order_Date,
            Customer_ID,
            Product_ID,
            Quantity,
            Unit_Price,
            Discount,
            Order_Status,
            dwh_creat_date

        FROM DeduplicatedSales
        WHERE rn = 1;

        TRUNCATE TABLE silver.erp_products;

        WITH DeduplicatedProducts AS (
            SELECT
                Product_ID,
                Product_Name,
                TRIM(Category) AS Category,
                TRIM(Sub_Category) AS Sub_Category,
                TRY_CAST(Cost_Price AS DECIMAL(18,4)) AS Cost_Price,

                ROW_NUMBER() OVER (
                    PARTITION BY Product_ID
                    ORDER BY Product_ID
                ) AS rn

            FROM bronze.erp_products
        )

        INSERT INTO silver.erp_products (
            Product_ID,
            Product_Name,
            Category,
            Sub_Category,
            Cost_Price
        )

        SELECT
            Product_ID,
            Product_Name,
            Category,
            Sub_Category,
            Cost_Price
        FROM DeduplicatedProducts
        WHERE rn = 1;

        
        
        TRUNCATE TABLE silver.crm_customers;

        WITH CleanedCustomers AS (
            SELECT
                TRIM(Customer_ID) AS Customer_ID,
                UPPER(TRIM(Full_Name)) AS Full_Name,
                TRIM(Email) AS Email,

                CASE
                    WHEN TRIM(Gender) IN ('Female', 'F') THEN 'Female'
                    WHEN TRIM(Gender) IN ('Male', 'M') THEN 'Male'
                    ELSE 'n/a'
                END AS Gender,

                TRIM(City) AS City,

                TRY_CONVERT(DATE, TRIM(Registration_Date), 23)
                    AS Registration_Date,

                COALESCE(Customer_Segment, 'n/a')
                    AS Customer_Segment,

                TRY_CONVERT(DATETIME2, TRIM(Last_Updated), 120)
                    AS Last_Updated

            FROM bronze.crm_customers
        ),

        RankedCustomers AS (
            SELECT
                *,
                ROW_NUMBER() OVER (
                    PARTITION BY Customer_ID
                    ORDER BY Last_Updated DESC
                ) AS rn

            FROM CleanedCustomers

            WHERE Customer_ID LIKE 'CUST-%'
              AND Registration_Date IS NOT NULL
              AND Last_Updated IS NOT NULL
              AND Last_Updated >= Registration_Date
        )

        INSERT INTO silver.crm_customers (
            Customer_ID,
            Full_Name,
            Email,
            Gender,
            City,
            Registration_Date,
            Customer_Segment,
            Last_Updated
        )

        SELECT
            Customer_ID,
            Full_Name,
            Email,
            Gender,
            City,
            Registration_Date,
            Customer_Segment,
            Last_Updated

        FROM RankedCustomers
        WHERE rn = 1;

        
        TRUNCATE TABLE silver.web_events;

        WITH CleanedEvents AS (

            SELECT
                TRIM(event_id) AS Event_ID,
                TRIM(customer_id) AS Customer_ID,
                TRIM(product_id) AS Product_ID,

                TRY_CONVERT(
                    DATETIMEOFFSET(0),
                    TRIM(event_timestamp),
                    127
                ) AS Event_Timestamp,

                TRY_CAST(TRIM(rating) AS INT) AS Rating,

                TRIM(comment) AS Comment,
                TRIM(device_type) AS Device_Type,
                TRIM(os) AS OS,
                TRIM(app_version) AS App_Version

            FROM bronze.web_events

        ),

        RankedEvents AS (

            SELECT
                *,
                ROW_NUMBER() OVER (
                    PARTITION BY Event_ID
                    ORDER BY Event_Timestamp DESC
                ) AS rn

            FROM CleanedEvents

            WHERE Event_ID LIKE 'EVT-%'
              AND Customer_ID LIKE 'CUST-%'
              AND Product_ID LIKE 'PRD-%'
              AND Event_Timestamp IS NOT NULL
              AND Rating > 0
              AND Rating < 6
              AND App_Version LIKE 'v%'

        )

        INSERT INTO silver.web_events (
            Event_ID,
            Customer_ID,
            Product_ID,
            Event_Timestamp,
            Rating,
            Comment,
            Device_Type,
            OS,
            App_Version
        )

        SELECT
            Event_ID,
            Customer_ID,
            Product_ID,
            Event_Timestamp,
            Rating,
            Comment,
            Device_Type,
            OS,
            App_Version

        FROM RankedEvents
        WHERE rn = 1;



    END TRY

    BEGIN CATCH

        PRINT 'Error occurred while loading Silver Layer';

        PRINT ERROR_MESSAGE();
        PRINT ERROR_NUMBER();
        PRINT ERROR_LINE();

        THROW;

    END CATCH
END;
