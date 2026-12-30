CREATE TABLE bronze.crm_customers (
    Customer_ID NVARCHAR(50),
    Full_Name NVARCHAR(100),
    Email NVARCHAR(100),
    Gender NVARCHAR(50),
    City NVARCHAR(50),
    Registration_Date NVARCHAR(50),
    Customer_Segment NVARCHAR(50),
    Last_Updated NVARCHAR(50)
);

CREATE TABLE bronze.erp_products (
    Product_ID NVARCHAR(50),
    Product_Name NVARCHAR(100),
    Category NVARCHAR(50),
    Sub_Category NVARCHAR(50),
    Cost_Price NVARCHAR(50)
);

CREATE TABLE bronze.erp_sales_historical (
    Invoice_ID NVARCHAR(50),
    Order_Date NVARCHAR(50),
    Customer_ID NVARCHAR(50),
    Product_ID NVARCHAR(50),
    Quantity NVARCHAR(50),
    Unit_Price NVARCHAR(50),
    Discount NVARCHAR(50),
    Order_Status NVARCHAR(50)
);

CREATE TABLE bronze.erp_sales_incremental_2026 (
    Invoice_ID NVARCHAR(50),
    Order_Date NVARCHAR(50),
    Customer_ID NVARCHAR(50),
    Product_ID NVARCHAR(50),
    Quantity NVARCHAR(50),
    Unit_Price NVARCHAR(50),
    Discount NVARCHAR(50),
    Order_Status NVARCHAR(50)
);

-- 3. جدول استقبال بيانات الـ JSON المتداخلة
CREATE TABLE bronze.web_events (
    event_id NVARCHAR(50),
    customer_id NVARCHAR(50),
    product_id NVARCHAR(50),
    event_timestamp NVARCHAR(50),
    rating NVARCHAR(50),
    comment NVARCHAR(MAX),
    device_type NVARCHAR(50),
    os NVARCHAR(50),
    app_version NVARCHAR(50)
);