select * from shopping_table;

-- ## 🛒 *Product Category & Discount Strategy*

-- 1. Which product categories have the highest total revenue?
select sum(Purchase_Amount_USD) as total_revenue , category 
from shopping_table
group by Category
order by total_revenue desc;

-- 2. Which categories have the *lowest sales volume but high average order value*?
select category , count(*) as sales_volume , avg(Purchase_Amount_USD) as avg_odervalue
from shopping_table
group by category
order by sales_volume asc , avg_odervalue desc;

-- 3. Which categories show *high return rates* or *low repeat purchases*?

-- 4. Are there categories with *seasonal spikes* in sales (e.g., winter jackets in Q4)?
SELECT 
    category,
    season,
    item_purchased,
    COUNT(*) AS purchase_count,
    SUM(Purchase_Amount_USD) AS total_sales,
    RANK() OVER (
        PARTITION BY season 
        ORDER BY SUM(Purchase_Amount_USD) DESC
    ) AS season_rank
FROM shopping_table
GROUP BY category, season, item_purchased
ORDER BY season, season_rank;

-- 5. Which categories have the *highest discount sensitivity* (sales increase significantly during discounts)?
select category , count(Discount_Applied) , sum(Purchase_Amount_USD)
from shopping_table
group by Category
order by count(Discount_Applied) desc;
-- 6. What is the *profit margin* per category, and how does it change with discounts?
-- 7. Are there categories where *discounts lead to higher customer retention*?

-- 9. Which age group contributes the *highest total card spend*?
select category,
      case 
           when age between 18 and 20 then  'teenage'
		   when age between 21 and 35 then  'young'
		   when age between 36 and 50 then  'adults'
		   when age between 51 and 70 then  'oldage' end as age_group,
payment_method , sum( purchase_amount_usd) as a
from shopping_table 
where Payment_Method like '% card'
group by Category,age_group,Payment_Method
order by a desc;

-- which age group ordered more no of time from diff locations?
select 
      case 
           when age between 18 and 20 then  'teenage'
		   when age between 21 and 35 then  'young'
		   when age between 36 and 50 then  'adults'
		   when age between 51 and 70 then  'oldage' end as age_group,
count(*) as no_time_purchased, location
from shopping_table
group by  age_group , location
order by no_time_purchased  desc;

-- which gender has more no of purchase ?
select gender , category, sum(Purchase_Amount_USD)
from shopping_table
group by gender , category
order by category desc;

select gender ,  sum(Purchase_Amount_USD)
from shopping_table
group by gender 
order by sum(Purchase_Amount_USD) desc;

SELECT 
    category,
    SUM(CASE WHEN gender = 'male' THEN purchase_amount_usd ELSE 0 END) AS male,
    SUM(CASE WHEN gender = 'female' THEN purchase_amount_usd ELSE 0 END) AS female
FROM shopping_table
GROUP BY category
ORDER BY (male + female) DESC;

-- list top 5 loctaion with most transactions
select location , count(Purchase_Amount_USD) as no_transaction 
from shopping_table
group by location
order by no_transaction desc limit 5;

-- find the top 3 payment methods used by coustomer with more than 5 previous purchase
select payment_method , count(*) as total_usage 
from shopping_table
where Previous_Purchases > 5 
group by Payment_Method
order by total_usage desc limit 3;

-- find the most popular item purchased by female customer
select Item_Purchased , count(*) as no_time_purchased 
from shopping_table
where gender = 'female'
group by Item_Purchased
order by no_time_purchased  desc;

-- which location and seson combination give the best avg purchase
select location , season, avg(Purchase_Amount_USD)
from shopping_table
group by location , season
order by avg(Purchase_Amount_USD) desc;

WITH SeasonLocationAvg AS (
    SELECT
        Location,
        Season,
        AVG(Purchase_Amount_USD) AS Avg_Purchase
    FROM shopping_table
    GROUP BY Location, Season
),
RankedSeasonLocation AS (
    SELECT *,
           RANK() OVER (PARTITION BY Season ORDER BY Avg_Purchase DESC) AS Rank_Within_Season
    FROM SeasonLocationAvg
)
SELECT
    Season,
    Location,
    Avg_Purchase
FROM RankedSeasonLocation
WHERE Rank_Within_Season = 1
ORDER BY Season;

SELECT
    t1.season,
    t1.location,
    t1.avg_amount
FROM (
    SELECT
        season,
        location,
        AVG(purchase_amount_usd) AS avg_amount,
        RANK()  OVER(PARTITION BY season ORDER BY AVG(purchase_amount_usd) DESC) AS rnk
    FROM shopping_table
    GROUP BY season, location
) AS t1
WHERE t1.rnk = 1;

SELECT season, location, avg_purchase
FROM (
    SELECT 
        season,
        location,
        AVG(Purchase_Amount_USD) AS avg_purchase,
        ROW_NUMBER() OVER (PARTITION BY season ORDER BY AVG(Purchase_Amount_USD) DESC) AS rn
    FROM shopping_table
    WHERE season IN ('Winter', 'Spring', 'Summer', 'Fall')
    GROUP BY season, location
) AS ranked
WHERE rn = 1
ORDER BY avg_purchase DESC;


-- how many unique customer made purchase in each season
select season ,count(distinct(Customer_ID)) as unique_customers 
from shopping_table
group by Season
order by unique_customers ;

-- identify which gender use promo code more frequently in each season
select season,
sum(case when gender = 'male' and  Promo_Code_Used ='yes' then 1 else 0 end) as male_PC_used,
sum(case when gender = 'female'and Promo_Code_Used ='yes' then 1 else 0 end) as female_PC_used
from shopping_table
group by Season
order by (male_PC_used+female_PC_used) desc;


-- [ OR ] 

SELECT 
    Season,
    SUM(CASE WHEN gender = 'male' and Promo_Code_Used = 'yes' then 1 ELSE 0 END) AS male_PC_used,
    SUM(CASE WHEN gender = 'female' and Promo_Code_Used = 'yes' then 1 ELSE 0 END) AS female_PC_used,
    CASE 
        WHEN SUM(CASE WHEN gender = 'male' and Promo_Code_Used = 'yes' then 1 ELSE 0 END) > 
             SUM(CASE WHEN gender = 'female' and Promo_Code_Used = 'yes' then 1 ELSE 0 END)THEN 'Male'
        WHEN SUM(CASE WHEN gender = 'male' and Promo_Code_Used = 'yes' then 1 ELSE 0 END) < 
             SUM(CASE WHEN gender = 'female' and Promo_Code_Used = 'yes' then 1 ELSE 0 END) THEN 'Female'
        ELSE 'Equal'
    END AS Most_Frequent_User
FROM 
    shopping_table
GROUP BY 
    Season
ORDER BY 
    (male_PC_used + female_PC_used) DESC;


