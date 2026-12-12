/* =====================================================================
   Carga del dataset "Supply Chain Datasets" (Kaggle) en MySQL
   ---------------------------------------------------------------------
   ANTES DE EJECUTAR:
   1. Copia los 5 CSV a una carpeta, por ejemplo C:/datos/supply_chain/
   2. Si usas otra carpeta, cambia C:/datos/supply_chain/ en todo el
      script con Ctrl+H (usa / y no \ en la ruta).
   3. En Workbench: Edit Connection > Advanced > Others:
         OPT_LOCAL_INFILE=1
      y vuelve a abrir la conexión.
   ===================================================================== */

SET GLOBAL local_infile = 1;

DROP DATABASE IF EXISTS supply_chain;
CREATE DATABASE supply_chain CHARACTER SET utf8mb4;
USE supply_chain;

/* ---------------------------------------------------------------------
   1. Tablas maestras (primero, por las foreign keys)
   --------------------------------------------------------------------- */

CREATE TABLE supplier_master (
    Supplier_ID              VARCHAR(10)  PRIMARY KEY,
    Supplier_Name            VARCHAR(50)  NOT NULL,
    Country                  VARCHAR(30),
    Region                   VARCHAR(20),
    On_Time_Delivery_Rate    DECIMAL(4,2),
    Certification_Level      VARCHAR(20),
    Preferred_Supplier_Flag  TINYINT
);

CREATE TABLE product_master (
    Product_ID            VARCHAR(10)  PRIMARY KEY,
    SKU                   VARCHAR(20)  NOT NULL,
    Product_Name          VARCHAR(50),
    Category              VARCHAR(20),
    Subcategory           VARCHAR(5),
    Unit                  VARCHAR(10),
    Unit_Cost             DECIMAL(10,2),
    Standard_Price        DECIMAL(10,2),
    Launch_Date           DATE,
    Discontinuation_Date  DATE NULL
);

CREATE TABLE customer_master (
    Customer_ID     VARCHAR(10)  PRIMARY KEY,
    Customer_Name   VARCHAR(50),
    Industry        VARCHAR(20),
    Market_Segment  VARCHAR(5),
    Country         VARCHAR(30),
    City            VARCHAR(30),
    Latitude        DECIMAL(9,4),
    Longitude       DECIMAL(9,4)
);

/* ---------------------------------------------------------------------
   2. Tablas de hechos
   --------------------------------------------------------------------- */

CREATE TABLE procurement_orders (
    PO_ID                  VARCHAR(10)  PRIMARY KEY,
    Supplier_ID            VARCHAR(10)  NOT NULL,
    Raw_Material_ID        VARCHAR(10)  NOT NULL,
    Order_Date             DATE         NOT NULL,
    Order_Quantity         INT,
    Unit_Cost              DECIMAL(12,4),
    Delivery_Date_Planned  DATE,
    Delivery_Date_Actual   DATE,
    Total_Cost             DECIMAL(14,4),
    FOREIGN KEY (Supplier_ID)     REFERENCES supplier_master(Supplier_ID),
    FOREIGN KEY (Raw_Material_ID) REFERENCES product_master(Product_ID)
);

CREATE TABLE sales_orders (
    Order_ID                 VARCHAR(12)  PRIMARY KEY,
    Customer_ID              VARCHAR(10)  NOT NULL,
    Product_ID               VARCHAR(10)  NOT NULL,
    Order_Date               DATE         NOT NULL,
    Order_Status             VARCHAR(15),
    Order_Quantity           INT,
    Unit_Price               DECIMAL(10,2),
    Discount                 DECIMAL(4,2),
    Shipping_Mode            VARCHAR(15),
    Shipping_Carrier         VARCHAR(15),
    Shipping_Date_Scheduled  DATE,
    Shipping_Date_Actual     DATE,
    Delivery_Status          VARCHAR(10),
    Late_Delivery_Risk_Flag  TINYINT,
    VAT_Rate                 DECIMAL(4,2),
    COGS                     DECIMAL(14,4),
    Unit_Price_Effective     DECIMAL(12,4),
    Order_Total              DECIMAL(14,4),
    VAT_Amount               DECIMAL(14,4),
    Profit_Per_Order         DECIMAL(14,4),
    FOREIGN KEY (Customer_ID) REFERENCES customer_master(Customer_ID),
    FOREIGN KEY (Product_ID)  REFERENCES product_master(Product_ID)
);

/* ---------------------------------------------------------------------
   3. Carga de los CSV (finales de línea LF y fechas en formato AAAA-MM-DD,
      así que se cargan tal cual)
   --------------------------------------------------------------------- */

LOAD DATA LOCAL INFILE 'C:/Users/pablo/Desktop/archive (1)/supplier_master.csv'
INTO TABLE supplier_master
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/Users/pablo/Desktop/archive (1)/product_master.csv'
INTO TABLE product_master
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(Product_ID, SKU, Product_Name, Category, Subcategory, Unit,
 Unit_Cost, Standard_Price, Launch_Date, @disc)
SET Discontinuation_Date = NULLIF(@disc, '');

LOAD DATA LOCAL INFILE 'C:/Users/pablo/Desktop/archive (1)/customer_master.csv'
INTO TABLE customer_master
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/Users/pablo/Desktop/archive (1)/procurement_orders.csv'
INTO TABLE procurement_orders
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/Users/pablo/Desktop/archive (1)/sales_orders.csv'
INTO TABLE sales_orders
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 2 LINES;

/* ---------------------------------------------------------------------
   4. Comprobación: deben salir 100 / 200 / 500 / 2000 / 20000
   --------------------------------------------------------------------- */

SELECT 'supplier_master'    AS tabla, COUNT(*) AS filas FROM supplier_master
UNION ALL SELECT 'product_master',     COUNT(*) FROM product_master
UNION ALL SELECT 'customer_master',    COUNT(*) FROM customer_master
UNION ALL SELECT 'procurement_orders', COUNT(*) FROM procurement_orders
UNION ALL SELECT 'sales_orders',       COUNT(*) FROM sales_orders;