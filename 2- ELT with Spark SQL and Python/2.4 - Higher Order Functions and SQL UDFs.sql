-- Databricks notebook source
-- MAGIC %md-sandbox
-- MAGIC
-- MAGIC <div  style="text-align: center; line-height: 0; padding-top: 9px;">
-- MAGIC   <img src="https://raw.githubusercontent.com/derar-alhussein/Databricks-Certified-Data-Engineer-Associate/main/Includes/images/bookstore_schema.png" alt="Databricks Learning" style="width: 600">
-- MAGIC </div>

-- COMMAND ----------

-- MAGIC %run ../Includes/Copy-Datasets

-- COMMAND ----------

-- MAGIC %python
-- MAGIC dbutils.widgets.text("dataset_bookstore", dataset_bookstore)

-- COMMAND ----------

SELECT * FROM orders

-- COMMAND ----------

-- MAGIC %md
-- MAGIC
-- MAGIC ## Filtering Arrays

-- COMMAND ----------

SELECT
  order_id,
  books,
  size(books),
  FILTER (books, i -> i.quantity >= 2) AS multiple_copies
FROM orders

-- COMMAND ----------

SELECT order_id, multiple_copies
FROM (
  SELECT
    order_id,
    FILTER (books, i -> i.quantity >= 2) AS multiple_copies
  FROM orders)
WHERE size(multiple_copies) > 0;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC
-- MAGIC ## Transforming Arrays

-- COMMAND ----------

SELECT
  order_id,
  books,
  TRANSFORM (
    books,
    b -> CAST(b.subtotal * 0.8 AS INT)
  ) AS subtotal_after_discount
FROM orders;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## ANY

-- COMMAND ----------

SELECT
  order_id,
  EXISTS (
    books,
    b -> b.book_id = "B01"
  ) AS b01_exist,
  books
FROM orders;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## ALL

-- COMMAND ----------

SELECT
  order_id,
  FORALL (
    books,
    b -> b.quantity > 1
  ) AS all_more_than_1,
  books
FROM orders;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ##

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## REDUCE

-- COMMAND ----------

SELECT
  order_id,
  AGGREGATE (
    books,
    0,
    (acc, b) -> acc + b.quantity
  ) AS total_quantity,
  books
FROM orders;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ##ZIP

-- COMMAND ----------

SELECT zip_with(array(1,2,3), array(10,20,30), (x, y) -> x + y) AS result;

-- COMMAND ----------

SELECT AGGREGATE(
    ARRAY(1, 2, 3),
    CAST(ARRAY() AS ARRAY<INT>),
    (acc, x) -> CONCAT(acc, ARRAY(x * 2))
) AS result;

-- COMMAND ----------

-- MAGIC %md
-- MAGIC ## User Defined Functions (UDF)

-- COMMAND ----------

CREATE OR REPLACE FUNCTION get_url(email STRING)
RETURNS STRING

RETURN concat("https://www.", split(email, "@")[1])

-- COMMAND ----------

SELECT email, get_url(email) domain
FROM customers

-- COMMAND ----------

DESCRIBE FUNCTION get_url

-- COMMAND ----------

DESCRIBE FUNCTION EXTENDED get_url

-- COMMAND ----------

CREATE FUNCTION site_type(email STRING)
RETURNS STRING
RETURN CASE 
          WHEN email like "%.com" THEN "Commercial business"
          WHEN email like "%.org" THEN "Non-profits organization"
          WHEN email like "%.edu" THEN "Educational institution"
          ELSE concat("Unknow extenstion for domain: ", split(email, "@")[1])
       END;

-- COMMAND ----------

SELECT email, site_type(email) as domain_category
FROM customers

-- COMMAND ----------

DROP FUNCTION get_url;
DROP FUNCTION site_type;

-- COMMAND ----------

CREATE OR REPLACE FUNCTION calculate_bmi(weight_kg DOUBLE, height_m DOUBLE)
RETURNS DOUBLE
LANGUAGE PYTHON
AS $$
return weight_kg / (height_m ** 2)
$$;


-- COMMAND ----------

select calculate_bmi(70, 1.8)

-- COMMAND ----------

DESCRIBE FUNCTION calculate_bmi

-- COMMAND ----------


