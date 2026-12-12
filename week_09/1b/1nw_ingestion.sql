CREATE DATABASE northwind_elt;

\c northwind_elt

CREATE SCHEMA IF NOT EXISTS bronze;
CREATE SCHEMA IF NOT EXISTS silver;
CREATE SCHEMA IF NOT EXISTS gold;

DROP TABLE IF EXISTS bronze.categories CASCADE;
CREATE TABLE bronze.categories (
    categoryid    INTEGER       PRIMARY KEY,
    categoryname  VARCHAR(50),
    description   VARCHAR(255)
);

DROP TABLE IF EXISTS bronze.customers CASCADE;
CREATE TABLE bronze.customers (
    customerid    INTEGER       PRIMARY KEY,
    customername  VARCHAR(100),
    contactname   VARCHAR(100),
    address       VARCHAR(150),
    city          VARCHAR(50),
    postalcode    VARCHAR(20),
    country       VARCHAR(50)
);

DROP TABLE IF EXISTS bronze.employees CASCADE;
CREATE TABLE bronze.employees (
    employeeid    INTEGER       PRIMARY KEY,
    lastname      VARCHAR(50),
    firstname     VARCHAR(50),
    birthdate     DATE,
    photo         VARCHAR(50),
    notes         TEXT
);

DROP TABLE IF EXISTS bronze.shippers CASCADE;
CREATE TABLE bronze.shippers (
    shipperid     INTEGER       PRIMARY KEY,
    shippername   VARCHAR(50),
    phone         VARCHAR(20)
);

DROP TABLE IF EXISTS bronze.suppliers CASCADE;
CREATE TABLE bronze.suppliers (
    supplierid    INTEGER       PRIMARY KEY,
    suppliername  VARCHAR(100),
    contactname   VARCHAR(100),
    address       VARCHAR(150),
    city          VARCHAR(50),
    postalcode    VARCHAR(20),
    country       VARCHAR(50),
    phone         VARCHAR(30)
);

DROP TABLE IF EXISTS bronze.products CASCADE;
CREATE TABLE bronze.products (
    productid     INTEGER       PRIMARY KEY,
    productname   VARCHAR(100),
    supplierid    INTEGER,
    categoryid    INTEGER,
    unit          VARCHAR(50),
    price         NUMERIC(10,2)
);

DROP TABLE IF EXISTS bronze.orders CASCADE;
CREATE TABLE bronze.orders (
    orderid       INTEGER       PRIMARY KEY,
    customerid    INTEGER,
    employeeid    INTEGER,
    orderdate     DATE,
    shipperid     INTEGER
);

DROP TABLE IF EXISTS bronze.orderdetails CASCADE;
CREATE TABLE bronze.orderdetails (
    orderdetailid INTEGER       PRIMARY KEY,
    orderid       INTEGER,
    productid     INTEGER,
    quantity      INTEGER
);

COPY bronze.categories
FROM '/tmp/Northwind/categories.csv'
WITH (FORMAT csv, DELIMITER ';', HEADER true, ENCODING 'UTF8');

COPY bronze.customers
FROM '/tmp/Northwind/customers.csv'
WITH (FORMAT csv, DELIMITER ';', HEADER true, ENCODING 'UTF8', FORCE_NULL (postalcode));

COPY bronze.employees
FROM '/tmp/Northwind/employees.csv'
WITH (FORMAT csv, DELIMITER ';', HEADER true, ENCODING 'UTF8');

COPY bronze.shippers
FROM '/tmp/Northwind/shippers.csv'
WITH (FORMAT csv, DELIMITER ';', HEADER true, ENCODING 'UTF8');

COPY bronze.suppliers
FROM '/tmp/Northwind/suppliers.csv'
WITH (FORMAT csv, DELIMITER ';', HEADER true, ENCODING 'UTF8');

COPY bronze.products
FROM '/tmp/Northwind/products.csv'
WITH (FORMAT csv, DELIMITER ';', HEADER true, ENCODING 'UTF8');

COPY bronze.orders
FROM '/tmp/Northwind/orders.csv'
WITH (FORMAT csv, DELIMITER ';', HEADER true, ENCODING 'UTF8');

COPY bronze.orderdetails
FROM '/tmp/Northwind/orderdetails.csv'
WITH (FORMAT csv, DELIMITER ';', HEADER true, ENCODING 'UTF8');

SELECT 'categories'   AS tabulka, COUNT(*) AS pocet_riadkov FROM bronze.categories
UNION ALL SELECT 'customers',    COUNT(*) FROM bronze.customers
UNION ALL SELECT 'employees',    COUNT(*) FROM bronze.employees
UNION ALL SELECT 'shippers',     COUNT(*) FROM bronze.shippers
UNION ALL SELECT 'suppliers',    COUNT(*) FROM bronze.suppliers
UNION ALL SELECT 'products',     COUNT(*) FROM bronze.products
UNION ALL SELECT 'orders',       COUNT(*) FROM bronze.orders
UNION ALL SELECT 'orderdetails', COUNT(*) FROM bronze.orderdetails;
