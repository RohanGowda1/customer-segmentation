select * from shopping_table;

-- 🛒 Purchase Behavior

-- Which product categories have the highest average purchase amount?
select  category,avg(purchase_amount_USD)as high_purchase
from shopping_table
group by Category
order by high_purchase;

-- Which categories show the highest discount application rate?
select category,max(Discount_Applied) from shopping_table group by Category;

-- Which categories have the lowest review ratings?
select category,min(Review_Rating), count(*) as total_review_rating from shopping_table group by Category order by min(Review_Rating) asc;

-- Which categories are most frequently purchased during promotional periods?
select category,count(Frequency_of_Purchases) from shopping_table 
where Promo_Code_Used = 'Yes' group by Category order by count(Frequency_of_Purchases) desc;

-- Which categories are most popular among subscribed users?
select category , count(Previous_Purchases) from shopping_table
 where Subscription_Status = 'Yes' group by Category order by count(Previous_Purchases) desc;
 

-- 💳 Spending & Demographics
-- Which age group has the highest average card spending?
select age , avg(Purchase_Amount_USD) from shopping_table where Payment_Method like'% card' group by age order by avg(Purchase_Amount_USD) desc;

-- How does spending vary by gender across categories?
select category, 
sum(case when gender = 'Male' then Purchase_Amount_USD else 0 end) as male_spendig ,
sum(case when gender = 'Female' then Purchase_Amount_USD else 0 end) as female_spendig 
from shopping_table 
group by Category;

-- Which locations show the highest average purchase amount?
select location,avg(Purchase_Amount_USD) from shopping_table group by location order by avg(Purchase_Amount_USD) desc;

-- Is there a correlation between age and frequency of purchases?
select age, Frequency_of_Purchases,
dense_rank() over(partition by Frequency_of_Purchases order by age) as frp
from shopping_table;

-- Do subscribed users spend more than non-subscribed users?
select sum(purchase_amount_usd)as used_spend , subscription_status
from shopping_table
where subscription_status in ('yes','no')
group by subscription_status
order by used_spend desc;

-- 📦 Shipping & Promo Behavior
-- Which shipping type is most preferred by high-value customers?
select Shipping_Type , sum(Purchase_Amount_USD)  ,
rank() over(order by sum(Purchase_Amount_USD) desc ) as rhc
from shopping_table
group by Shipping_Type
order by  sum(Purchase_Amount_USD) desc;

-- How often do promo codes get used by frequent shoppers?
select Frequency_of_Purchases,
count(case when Promo_Code_Used='yes' then 1 end) as used_promo_code
from shopping_table
group by Frequency_of_Purchases
order by used_promo_code desc;

-- Is there a link between shipping type and review rating?

-- Which payment method is most preferred by customers?
select count(payment_method),Payment_Method
from shopping_table
group by Payment_Method
order by count(payment_method) desc;

-- Do customers who use promo codes tend to leave higher ratings?
select count(*) , Review_Rating
from shopping_table 
where Promo_Code_Used in ('yes','no')
group by Promo_Code_Used
order by Review_Rating desc;