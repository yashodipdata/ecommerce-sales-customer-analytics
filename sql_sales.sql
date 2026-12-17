
-- =====================================================
-- 1. DATABASE AND TABLE SETUP
-- =====================================================
CREATE DATABASE ecommerce_project;

USE ecommerce_project;

CREATE TABLE ecommerce_sales (
    Order_ID VARCHAR(20),
    Order_Date DATE,
    Customer_ID VARCHAR(20),
    Customer_Name VARCHAR(100),
    Region VARCHAR(30),
    City VARCHAR(50),
    Product VARCHAR(100),
    Category VARCHAR(50),
    Quantity INT,
    Unit_Price DECIMAL(10,2),
    Discount DECIMAL(5,2),
    Sales DECIMAL(12,2),
    Profit DECIMAL(12,2),
    Payment_Mode VARCHAR(50)
);

-- =====================================================
-- 2. DATA QUALITY CHECKS AND DEDUPLICATION
-- =====================================================
select count(*) from ecommerce_sales;
select count(distinct order_id) from ecommerce_sales;
SELECT COUNT(*) AS blank_order_ids
FROM ecommerce_sales
WHERE Order_ID IS NULL
   OR Order_ID = '';
   SELECT MIN(Order_ID) AS first_order,
       MAX(Order_ID) AS last_order
FROM ecommerce_sales;
SELECT Order_ID, COUNT(*) AS row_count
FROM ecommerce_sales
GROUP BY Order_ID
HAVING COUNT(*) > 1
ORDER BY row_count DESC;
SELECT COUNT(*) AS unique_rows
FROM (
    SELECT DISTINCT *
    FROM ecommerce_sales
) AS x;
CREATE TABLE ecommerce_sales_clean AS
SELECT DISTINCT *
FROM ecommerce_sales;
SELECT COUNT(*) AS total_rows
FROM ecommerce_sales_clean;


-- =====================================================
-- 3. SALES, PRODUCT, CUSTOMER AND REGIONAL ANALYSIS
-- =====================================================
select product, sum(sales) as maximum_sales from ecommerce_sales_clean group by product order by sum(sales) desc limit 1;

select category, sum(profit) as total_profit from ecommerce_sales_clean group by category order by sum(profit) desc limit 1;

select region, sum(sales) as total_sales from ecommerce_sales_clean group by region order by total_sales desc;

select month(order_date) as months, year(order_date) as years, sum(sales) from ecommerce_sales_clean group by month(Order_Date), year(order_date)  order by months asc;

select product, sum(sales) as sales from ecommerce_sales_clean group by Product order by sales desc;

select customer_id, sum(sales) as sales from ecommerce_sales_clean group by Customer_ID order by sales desc limit 10;

select  avg(sales) as avg_sales from ecommerce_sales_clean;

SELECT
    Product,
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit
FROM ecommerce_sales_clean
GROUP BY Product
ORDER BY total_sales DESC;
SELECT
    Product,
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS profit_margin
FROM ecommerce_sales_clean
GROUP BY Product
ORDER BY profit_margin;

-- =====================================================
-- 4. WINDOW FUNCTIONS AND PERIOD-OVER-PERIOD ANALYSIS
-- =====================================================
SELECT
    month,
    total_sales,
    LAG(total_sales) OVER (ORDER BY month) AS previous_month_sales
FROM (
    SELECT
        DATE_FORMAT(Order_Date, '%Y-%m') AS month,
        SUM(Sales) AS total_sales
    FROM ecommerce_sales_clean
    GROUP BY DATE_FORMAT(Order_Date, '%Y-%m')
) AS a
ORDER BY month;

SELECT
    month,
    total_sales,
    previous_month_sales,
    ROUND(
        (total_sales - previous_month_sales)
        / previous_month_sales * 100,
        2
    ) AS growth_percentage
FROM (
    SELECT
        DATE_FORMAT(Order_Date, '%Y-%m') AS month,
        SUM(Sales) AS total_sales,
        LAG(SUM(Sales)) OVER (
            ORDER BY DATE_FORMAT(Order_Date, '%Y-%m')
        ) AS previous_month_sales
    FROM ecommerce_sales_clean
    GROUP BY DATE_FORMAT(Order_Date, '%Y-%m')
) AS a
ORDER BY month;

select region, sum(profit) as profit from ecommerce_sales_clean group by region order by profit desc;

-- Find the most profitable product Laptop	4588780.28
select product, sum(profit) as profit from ecommerce_sales_clean group by product order by profit desc;

-- Find products with negative total profit

select product, sum(profit) as profit from ecommerce_sales_clean group by product having sum(profit) < 0;

-- Find the top 5 customers by sales in each region using a CTE and DENSE_RANK()
WITH customer_sales AS (
    SELECT
        Customer_ID,
        Region,
        SUM(Sales) AS total_sales
    FROM ecommerce_sales_clean
    GROUP BY Customer_ID, Region
),
customer_rank AS (
    SELECT
        Customer_ID,
        Region,
        total_sales,
        DENSE_RANK() OVER(
            PARTITION BY Region
            ORDER BY total_sales DESC
        ) AS rnk
    FROM customer_sales
)
SELECT *
FROM customer_rank
WHERE rnk <= 5
ORDER BY Region, rnk;

-- Find customers whose total sales are greater than the overall average customer sales

SELECT customer_id,
       SUM(sales) AS total_sales
FROM ecommerce_sales_clean
GROUP BY customer_id
HAVING SUM(sales) > (
    SELECT AVG(customer_total)
    FROM (
        SELECT customer_id,
               SUM(sales) AS customer_total
        FROM ecommerce_sales_clean
        GROUP BY customer_id
    ) AS x
);

-- Find the product with the highest total sales in each category.

select product, category, sales from (select product, category,sum(sales) as sales, dense_rank() over(partition by category order by sum(sales) desc) as rnk from ecommerce_sales_clean group by product, category ) as a where rnk=1;

-- Find the month with the highest sales in each year.

select year, month, sales from (select year(order_date) as year, month(order_date) as month, sum(sales) as sales , dense_rank() over(partition by year(order_date) order by sum(sales) desc) as rnk from ecommerce_sales_clean group by year,  month) as a where rnk=1;

-- Find products whose total sales are greater than the overall average product sales.

SELECT
    Product,
    SUM(Sales) AS total_sales
FROM ecommerce_sales_clean
GROUP BY Product
HAVING SUM(Sales) > (
    SELECT AVG(product_sales)
    FROM (
        SELECT
            Product,
            SUM(Sales) AS product_sales
        FROM ecommerce_sales_clean
        GROUP BY Product
    ) AS x
)
ORDER BY total_sales DESC;

-- Create a sales category for each product:
-- Sales ≥ ₹50,000,000 → High
-- Sales ≥ ₹10,000,000 → Medium
-- Sales < ₹10,000,000 → Low

select product, category, sum(sales) as sales , case 
when sum(sales)>= 50000000 then 'high'
when sum(sales) >= 10000000 then 'medium'
else 'low'
end as sales_category
from ecommerce_sales_clean group by product, category;

-- Find the top 3 products by total sales using DENSE_RANK().
select product, sales from ( select product, sum(sales) as sales, dense_rank() over(order by sum(sales) desc ) as rnk from ecommerce_sales_clean group by product) as a where rnk<=3;


-- Find the top 5 products with the highest number of loss-making orders.
-- Laptop	76846250.00
-- Smartphone	48410600.00
-- Office Chair	10720625.00

SELECT Product,
       COUNT(Product) AS loss_orders
FROM ecommerce_sales_clean
WHERE Profit < 0
GROUP BY Product
ORDER BY loss_orders DESC
LIMIT 5;

-- Find the product with the highest average profit per order

select product , avg(profit) as avg_profit from ecommerce_sales_clean group by product order by avg(profit) desc limit 1;

-- Find customers who placed more than 5 orders
select customer_id, count(order_id) as total_order from ecommerce_sales_clean group by Customer_ID having count(order_id) >5;

-- Find the top 5 customers who generated the highest total profit.
select customer_id , sum(profit) as profit from ecommerce_sales_clean group by Customer_ID order by sum(profit) desc limit 5;

-- Find the region with the highest average order value.

 select region, avg(sales) as order_value from ecommerce_sales_clean group by region order by avg(sales) desc limit 1;

-- Find the payment mode that generates the highest total sales

select payment_mode, sum(sales) as sales from ecommerce_sales_clean group by Payment_Mode order by sum(sales) desc limit 1;

-- Find the top-selling product in each region based on total sales.

select region, product, sales from(select region, product, sum(sales) as sales, dense_rank() over(partition by region order by sum(sales) desc) as rnk from ecommerce_sales_clean group by region, product) as a where rnk=1;

-- Find the customers who have placed the highest number of orders. Return the top 5 customers

select customer_id, count(order_id) as orders from  ecommerce_sales_clean group by  customer_id order by count(order_id) desc limit 5;

-- Find the category with the highest average profit per order.

select category, avg(profit) as profit from ecommerce_sales_clean group  by category order by avg(profit) desc limit 1;

-- Find the month with the lowest total sales.
select month(order_date) as month,year(Order_Date) as year , sum(sales) as sales from ecommerce_sales_clean group by month(Order_Date), year(Order_Date) order by sum(sales) asc ;

-- Find the product with the highest total quantity sold.
select product , count(quantity) as total_quentity from ecommerce_sales_clean group by product order by count(quantity) desc ;

-- Find the top 3 regions with the highest total profit.
select region, sum(profit) as profit from ecommerce_sales_clean group by region order by sum(profit) desc;

-- Find the top 2 products by sales within each category.
select product, category, sales from(select product, category,  sum(sales) AS sales, dense_rank() over(partition by Category order by sum(sales) desc) as rnk from ecommerce_sales_clean group by product, category) as a where rnk <=2;

-- Find customers whose total sales are greater than ₹100,000.
select customer_id, sum(sales) as total_sales from ecommerce_sales_clean group by customer_id having sum(sales)> 100000;

-- Find the products where the average discount is greater than 15%.
select product, avg(discount) as discount from ecommerce_sales_clean group by product having avg(discount) > 0.15;

-- Find the region where the average profit per order is the highest.
select region, avg(profit)  as avg_profit from ecommerce_sales_clean group by region order by avg(profit) desc limit 1;

-- Find the top 3 customers with the highest average order value.
select customer_id, avg(sales) as sales from ecommerce_sales_clean group by customer_id order by avg(sales) desc limit 3;

-- Find the category with the highest total sales and highest total profit together.
select category, sum(sales) as total_sales, sum(profit) as total_profit from ecommerce_sales_clean group by category limit 1;

-- Find the product with the highest profit margin.
select product, sum(sales) as sales, sum(profit) as profit , round(sum(profit)/sum(sales) * 100,2) as profit_margine from ecommerce_sales_clean group by product order by profit_margine desc limit 1;

-- Find products that have a profit margin below 10%.
select product, sum(profit) as profit, sum(sales) sales , round(sum(profit)/sum(sales)*100, 2)as profit_margin from ecommerce_sales_clean group by product having profit_margin <=10;

-- Find the region with the highest profit margin.
select region, sum(profit) as profit, sum(sales) as sales, round(sum(profit)/sum(sales) *100,2)as profit_margin from ecommerce_sales_clean group by region order by profit_margin desc;

-- Find the top 3 products with the highest total profit margin.
select product, sum(profit)  as profit, sum(sales) as sales ,  round(sum(profit)/sum(sales)*100,2) as profit_margine from ecommerce_sales_clean group by product order by profit_margine desc limit 3;

-- Find the top 5 customers based on total quantity purchased.
select customer_id, sum(quantity) as quantity from ecommerce_sales_clean group by customer_id order by sum(quantity) desc limit 5 ;

-- Find the product with the highest average discount.
select product, avg(discount) as avg_discount from ecommerce_sales group by product order by avg(discount) desc limit 1;

-- Find the top 3 products with the highest total number of orders.
select product, count(order_id) as total_orders from ecommerce_sales_clean group by product order by count(order_id) desc limit 3;

-- Find the top 3 products with the highest total quantity sold, along with their total sales.
select product, sum(sales) as sales, count(quantity) as quantity from ecommerce_sales group by product order by count(quantity) desc limit 3;

-- Find the top 5 customers by total sales, but show only customers who placed at least 5 orders.
select customer_id, sum(sales) as sales , count(order_id) as total_order from ecommerce_sales_clean group by customer_id having count(order_id)>=5 order by sum(sales) desc limit 5;

-- Find the product that generated the highest total sales among orders with a discount of 20% or more.
select product, discount,  sum(sales) as sales, count(order_id) as orders from ecommerce_sales_clean group by product, discount having discount > 0.20 order by sum(sales) desc limit 1;

-- Find the top 5 products with the highest total profit from orders where the discount is less than 10%.
select product,  sum(profit) as profit from ecommerce_sales_clean where discount < 0.10 group by product   order by sum(profit) desc limit 5;

-- Find the top 3 regions with the highest number of loss-making orders (Profit < 0).
select region, count(order_id) as orders from ecommerce_sales_clean where profit < 0 group by region order by orders desc limit 3;

-- Find the top 3 products with the highest average sales per order.
select product, avg(sales) as sales from ecommerce_sales_clean group by product order by avg(sales) desc limit 3;

-- Find the top 3 customers who generated the highest total profit, but only include customers who placed at least 3 orders.
select customer_id, sum(profit) as total_profit , count(order_id) as orders from  ecommerce_sales_clean group by customer_id having count(order_id) >= 3 order by sum(profit) desc limit 3;