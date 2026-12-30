create or alter procedure bronze.load_bronze as
BEGIN
        BEGIN TRY

        truncate table bronze.crm_customers;
        bulk insert bronze.crm_customers
        from 'C:\Users\Mohamed\Desktop\Data WareHouse\crm_customers.csv'
        with (
		        Firstrow = 2,
		        fieldterminator = ',',
		        tablock
        );
        truncate table bronze.erp_products;
        bulk insert bronze.erp_products
        from 'C:\Users\Mohamed\Desktop\Data WareHouse\erp_products.csv'
        with (
		        Firstrow = 2,
		        fieldterminator = ',',
		        tablock
        );
        truncate table bronze.erp_sales_historical;
        bulk insert bronze.erp_sales_historical
        from 'C:\Users\Mohamed\Desktop\Data WareHouse\erp_sales_historical.csv'
        with (
		        Firstrow = 2,
		        fieldterminator = ',',
		        tablock
        );

        truncate table bronze.erp_sales_incremental_2026;
        bulk insert bronze.erp_sales_incremental_2026
        from 'C:\Users\Mohamed\Desktop\Data WareHouse\erp_sales_incremental_2026.csv'
        with (
		        Firstrow = 2,
		        fieldterminator = ',',
		        tablock
        );




        -- Load JSON File

        DECLARE @json NVARCHAR(MAX);

        SELECT @json = BulkColumn
        FROM OPENROWSET(
            BULK 'C:\Users\Mohamed\Desktop\Data WareHouse\web_events.json',
            SINGLE_CLOB
        ) AS json_file;
        TRUNCATE TABLE bronze.web_events;
        INSERT INTO bronze.web_events
        SELECT
            event_id,
            customer_id,
            product_id,
            event_timestamp,
            rating,
            comment,
            device_type,
            os,
            app_version
        FROM OPENJSON(@json)
        WITH (
            event_id NVARCHAR(50),
            customer_id NVARCHAR(50),
            product_id NVARCHAR(50),
            event_timestamp NVARCHAR(50),
            rating NVARCHAR(50) '$.review.rating',
            comment NVARCHAR(MAX) '$.review.comment',
            device_type NVARCHAR(50) '$.device_info.device_type',
            os NVARCHAR(50) '$.device_info.os',
            app_version NVARCHAR(50) '$.device_info.app_version'
        );

        END TRY

        BEGIN CATCH 
        
        PRINT 'An error occurred during Bronze Loading';

        PRINT ERROR_MESSAGE();
        PRINT ERROR_NUMBER();
        PRINT ERROR_LINE();
        PRINT ERROR_PROCEDURE();

        THROW;

        END CATCH

END




