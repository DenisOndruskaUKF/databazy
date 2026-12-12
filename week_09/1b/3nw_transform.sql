\c northwind_elt

CREATE SCHEMA IF NOT EXISTS gold;

DROP TABLE IF EXISTS gold.fact_orderdetails;
DROP TABLE IF EXISTS gold.dim_date;
DROP TABLE IF EXISTS gold.dim_customers;
DROP TABLE IF EXISTS gold.dim_employees;
DROP TABLE IF EXISTS gold.dim_products;
DROP TABLE IF EXISTS gold.dim_suppliers;
DROP TABLE IF EXISTS gold.dim_shippers;

CREATE TABLE gold.dim_date (
    date_key      INTEGER      PRIMARY KEY,
    full_date     DATE         NOT NULL UNIQUE,
    day           SMALLINT     NOT NULL,
    day_of_week   SMALLINT     NOT NULL,
    day_name      VARCHAR(10)  NOT NULL,
    week          SMALLINT     NOT NULL,
    month         SMALLINT     NOT NULL,
    month_name    VARCHAR(10)  NOT NULL,
    quarter       SMALLINT     NOT NULL,
    year          SMALLINT     NOT NULL
);

CREATE TABLE gold.dim_customers (
    customer_key  INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id   INTEGER      NOT NULL UNIQUE,
    customer_name VARCHAR(100),
    contact_name  VARCHAR(100),
    address       VARCHAR(150),
    city          VARCHAR(50),
    postal_code   VARCHAR(20),
    country       VARCHAR(50)
);

CREATE TABLE gold.dim_employees (
    employee_key  INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    employee_id   INTEGER      NOT NULL UNIQUE,
    first_name    VARCHAR(50),
    last_name     VARCHAR(50),
    full_name     VARCHAR(101),
    birth_date    DATE,
    photo         VARCHAR(50),
    notes         TEXT
);

CREATE TABLE gold.dim_products (
    product_key          INTEGER       GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id           INTEGER       NOT NULL UNIQUE,
    product_name         VARCHAR(100),
    unit                 VARCHAR(50),
    price                NUMERIC(10,2),
    category_id          INTEGER,
    category_name        VARCHAR(50),
    category_description VARCHAR(255)
);

CREATE TABLE gold.dim_suppliers (
    supplier_key  INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_id   INTEGER      NOT NULL UNIQUE,
    supplier_name VARCHAR(100),
    contact_name  VARCHAR(100),
    address       VARCHAR(150),
    city          VARCHAR(50),
    postal_code   VARCHAR(20),
    country       VARCHAR(50),
    phone         VARCHAR(30)
);

CREATE TABLE gold.dim_shippers (
    shipper_key   INTEGER      GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    shipper_id    INTEGER      NOT NULL UNIQUE,
    shipper_name  VARCHAR(50),
    phone         VARCHAR(20)
);

CREATE TABLE gold.fact_orderdetails (
    orderdetail_id INTEGER       PRIMARY KEY,
    order_id       INTEGER       NOT NULL,
    date_key       INTEGER       NOT NULL REFERENCES gold.dim_date(date_key),
    customer_key   INTEGER       NOT NULL REFERENCES gold.dim_customers(customer_key),
    employee_key   INTEGER       NOT NULL REFERENCES gold.dim_employees(employee_key),
    shipper_key    INTEGER       NOT NULL REFERENCES gold.dim_shippers(shipper_key),
    product_key    INTEGER       NOT NULL REFERENCES gold.dim_products(product_key),
    supplier_key   INTEGER       NOT NULL REFERENCES gold.dim_suppliers(supplier_key),
    quantity       INTEGER       NOT NULL,
    unit_price     NUMERIC(10,2) NOT NULL,
    total_price    NUMERIC(12,2) NOT NULL
);

INSERT INTO gold.dim_date
    (date_key, full_date, day, day_of_week, day_name, week, month, month_name, quarter, year)
SELECT DISTINCT
    TO_CHAR(o.orderdate, 'YYYYMMDD')::INTEGER,
    o.orderdate,
    EXTRACT(DAY     FROM o.orderdate),
    EXTRACT(ISODOW  FROM o.orderdate),
    TRIM(TO_CHAR(o.orderdate, 'Day')),
    EXTRACT(WEEK    FROM o.orderdate),
    EXTRACT(MONTH   FROM o.orderdate),
    TRIM(TO_CHAR(o.orderdate, 'Month')),
    EXTRACT(QUARTER FROM o.orderdate),
    EXTRACT(YEAR    FROM o.orderdate)
FROM silver.stg_orders o
WHERE o.orderdate IS NOT NULL
ORDER BY o.orderdate;

INSERT INTO gold.dim_customers
    (customer_id, customer_name, contact_name, address, city, postal_code, country)
SELECT
    customerid, customername, contactname, address, city, postalcode, country
FROM silver.stg_customers
ORDER BY customerid;

INSERT INTO gold.dim_employees
    (employee_id, first_name, last_name, full_name, birth_date, photo, notes)
SELECT
    employeeid, firstname, lastname, firstname || ' ' || lastname, birthdate, photo, notes
FROM silver.stg_employees
ORDER BY employeeid;

INSERT INTO gold.dim_products
    (product_id, product_name, unit, price, category_id, category_name, category_description)
SELECT
    p.productid, p.productname, p.unit, p.price,
    c.categoryid, c.categoryname, c.description
FROM silver.stg_products p
LEFT JOIN silver.stg_categories c ON c.categoryid = p.categoryid
ORDER BY p.productid;

INSERT INTO gold.dim_suppliers
    (supplier_id, supplier_name, contact_name, address, city, postal_code, country, phone)
SELECT
    supplierid, suppliername, contactname, address, city, postalcode, country, phone
FROM silver.stg_suppliers
ORDER BY supplierid;

INSERT INTO gold.dim_shippers
    (shipper_id, shipper_name, phone)
SELECT
    shipperid, shippername, phone
FROM silver.stg_shippers
ORDER BY shipperid;

INSERT INTO gold.fact_orderdetails
    (orderdetail_id, order_id, date_key, customer_key, employee_key, shipper_key,
     product_key, supplier_key, quantity, unit_price, total_price)
SELECT
    od.orderdetailid,
    od.orderid,
    dd.date_key,
    dc.customer_key,
    de.employee_key,
    ds.shipper_key,
    dp.product_key,
    dsu.supplier_key,
    od.quantity,
    p.price,
    od.quantity * p.price
FROM silver.stg_orderdetails od
JOIN silver.stg_orders    o   ON o.orderid      = od.orderid
JOIN silver.stg_products  p   ON p.productid    = od.productid
JOIN gold.dim_date        dd  ON dd.full_date   = o.orderdate
JOIN gold.dim_customers   dc  ON dc.customer_id = o.customerid
JOIN gold.dim_employees   de  ON de.employee_id = o.employeeid
JOIN gold.dim_shippers    ds  ON ds.shipper_id  = o.shipperid
JOIN gold.dim_products    dp  ON dp.product_id  = p.productid
JOIN gold.dim_suppliers   dsu ON dsu.supplier_id = p.supplierid
ORDER BY od.orderdetailid;

SELECT 'dim_date'        AS tabulka, COUNT(*) AS pocet_riadkov FROM gold.dim_date
UNION ALL SELECT 'dim_customers',  COUNT(*) FROM gold.dim_customers
UNION ALL SELECT 'dim_employees',  COUNT(*) FROM gold.dim_employees
UNION ALL SELECT 'dim_products',   COUNT(*) FROM gold.dim_products
UNION ALL SELECT 'dim_suppliers',  COUNT(*) FROM gold.dim_suppliers
UNION ALL SELECT 'dim_shippers',   COUNT(*) FROM gold.dim_shippers
UNION ALL SELECT 'fact_orderdetails', COUNT(*) FROM gold.fact_orderdetails;

SELECT
    d.year,
    p.category_name,
    SUM(f.total_price) AS trzby
FROM gold.fact_orderdetails f
JOIN gold.dim_date     d ON d.date_key    = f.date_key
JOIN gold.dim_products p ON p.product_key = f.product_key
GROUP BY d.year, p.category_name
ORDER BY d.year, trzby DESC;
