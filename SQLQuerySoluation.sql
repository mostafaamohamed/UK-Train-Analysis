use uk_train
select * from railway
------------------------------------------------------------------------
---%General Trip Analysis%
------------------------------------------------------------------------
------------------------------------------------------------------------
--------------------1-Total Transactions--------------------------------
select count(distinct transaction_id) as total_transacion
from railway
------------------2-Total Revenue---------------------------------------
select sum(price) as total_revenue
from railway
------------------3-Top Departure Stations-------------------------------
select count(transaction_id) as total_transaction, departure_station
from railway 
group by departure_station
order by total_transaction desc
------------------4-Top Arrival Destinations-----------------------------
select count(transaction_id) as total_transaction, arrival_destination
from railway 
group by arrival_destination
order by total_transaction desc
-------------------------------------------------------------------------
-------------------------------------------------------------------------
-------------------------------------------------------------------------
---%Timing & Delay Analysis%
-------------------------------------------------------------------------
------------------1-Delayed Trips Count----------------------------------
select count(transaction_id) as [total tranaction], journey_status
from railway
where journey_status = 'Delayed'
group by journey_status
------------------2-Average Delay (Minutes)----------------------------------
select avg(delay_minutes) as avg_delady_minutes
from 
	(
select DATEDIFF(minute, arrival_time, actual_arrival_time) as delay_minutes
from railway
where journey_status = 'Delayed'
) as delay_minutes_table
--another soulation 
alter table railway 
add  delay_minutes int

update railway
set delay_minutes =
 DATEDIFF(minute, arrival_time, actual_arrival_time) 
from railway
where journey_status = 'Delayed'

select avg(delay_minutes)
from railway 
------------------3-Top 5 Delaying Departure Stations-------------------------------
select top 5 departure_station,count(delay_minutes) as Total_delays,sum(delay_minutes) as  sum_delays_minutes
from railway 
where delay_minutes is not null
group by departure_station
order by Total_delays desc 
------------------4-Delay Rate (%)------------------------------------------------
select departure_station, cast(round(cast(total_delay as float) / total_transaction,2) * 100 as varchar(50)) + '%' as delay_rate 
from
(
	select
	departure_station,
	count(distinct transaction_id) as total_transaction, 
	sum(case when delay_minutes is not null then 1 else 0 end) as total_delay
	from railway
	group by departure_station
) As total_delay_table
--œÌ ‰”»… «· «ŒÌ—«  »«·‰”»Â ··⁄œœ «·ﬂ·Ì ··—Õ·«  «··Ì Œ—Ã  „‰ „Õÿ… ”
select *
from railway
where departure_station = 'Edinburgh Waverley'
------------------5-Most Delayed Routes------------------------------------------------
	select
	departure_station,
	count(distinct transaction_id) as total_transaction, 
	sum(case when delay_minutes is not null then 1 else 0 end) as total_delay
	from railway
	group by departure_station
	order by total_delay desc
-------------------------------------------------------------------------
-------------------------------------------------------------------------
-------------------------------------------------------------------------
---Payment & Refund Analysis
-------------------------------------------------------------------------
------------------1-Payment Method Analysis--------------------------------------------
select 
	payment_method ,
	count(distinct transaction_id) as total_transaction
from railway
group by Payment_Method
------------------2-Refund Request Count--------------------------------------------
select count(refund_request)
from railway
where Refund_Request = 1
------------------3-Refund Rate (%)--------------------------------------------
select cast(round(cast(total_refund as float) / nullif(total_delay,0),2)as varchar(max)) + '%'
from
(
select 
sum(cast(refund_request as int)) as total_refund,
sum(case when journey_status = 'Delayed' then 1 else 0 end) as total_delay
from railway
)as total_refund_table
-------------------------------------------------------------------------
-------------------------------------------------------------------------
-------------------------------------------------------------------------
---Ticket & Railcard Analysis
-------------------------------------------------------------------------
------------------1-Railcard Usage--------------------------------------------
select *
from railway

select
	railcard,
	count(Transaction_ID) as total_transaction
from railway
group by Railcard
------------------2-Railcard Delay Analysis--------------------------------------------
SELECT 
    railcard,
    COUNT(delay_minutes) AS delay_count
FROM railway
WHERE delay_minutes IS NOT NULL
GROUP BY railcard;
------------------3-Revenue by Ticket Class--------------------------------------------
select 
	sum(price) as total_revenue,
	ticket_class
from railway
group by Ticket_Class
------------------4-Trips by Ticket Type--------------------------------------------
select
	ticket_type,
	count(distinct transaction_id)
from railway
group by Ticket_Type
------------------5-Delay by Ticket Type--------------------------------------------
SELECT 
    Ticket_Type,
    COUNT(delay_minutes) AS delay_count
FROM railway
WHERE delay_minutes IS NOT NULL
GROUP BY Ticket_Type;
-------------------------------------------------------------------------
-------------------------------------------------------------------------
-------------------------------------------------------------------------
---Advanced Date/Time Analysis
-------------------------------------------------------------------------
------------------1-Trips by Day of Week--------------------------------------------
select * from railway

select
	DATENAME(weekday,date_of_journey) as day_name,
	count(distinct Transaction_ID) as total_transaction
from railway
group by DATENAME(weekday,date_of_journey)
order by total_transaction desc
------------------2-Peak Purchase Hours--------------------------------------------
select
	DATEPART(HOUR,time_of_purchase) as hour_number,
	count(distinct Transaction_ID)as total_transaction
from railway
group by DATEPART(HOUR,time_of_purchase)
order by total_transaction desc
------------------3-Monthly Seasonality--------------------------------------------
select
	DATEPART(MONTH,Date_of_Purchase) as month_number,
	count(distinct Transaction_ID)as total_transaction
from railway
group by DATEPART(MONTH,Date_of_Purchase)
order by case DATEPART(MONTH,Date_of_Purchase)
			when 12 then 1
			when 1 then 2
			when 2 then 3 
			when 3 then 4
			when 4 then 5
			end
------------------4-Yearly Analysis--------------------------------------------
select
	DATEPART(YEAR,Date_of_Purchase) as yrar_number,
	count(distinct Transaction_ID)as total_transaction
from railway
group by DATEPART(YEAR,Date_of_Purchase)
------------------5-Monthly Trip Trend--------------------------------------------
select
	DATEPART(YEAR,Date_of_Purchase) as year_number,
	DATEPART(MONTH,Date_of_Purchase) as month_number,
	count(distinct Transaction_ID)as total_transaction
from railway
group by 
	DATEPART(YEAR,Date_of_Purchase), 
	DATEPART(MONTH,Date_of_Purchase)
order by DATEPART(YEAR,Date_of_Purchase)
------------------6-Busiest Travel Days (Top 5)--------------------------------------------
select top 5
	count(transaction_id) as total_journey,
	Date_of_Journey
from railway
group by date_of_journey
order by total_journey desc
------------------7-Revenue by Month & Class--------------------------------------------
select 
	sum(price) as total_revenue,
	datepart(month,Date_of_Purchase) as month_number,
	datepart(year,date_of_purchase) as year_number,
	ticket_class
from railway
group by 
		ticket_class,
		datepart(month,Date_of_Purchase),
		datepart(year,date_of_purchase)
order by 

	datepart(year,date_of_purchase),
	datepart(month,Date_of_Purchase),
	ticket_class
------------------8-Ticket Purchase Day Analysis--------------------------------------------
select 
    DATENAME(WEEKDAY, date_of_purchase) as  day_name,  
    COUNT(DISTINCT Transaction_ID) as total_transactions
from railway
group by 
    DATENAME(WEEKDAY, date_of_purchase)

select 
	COUNT(DISTINCT Transaction_ID) as total_transactions,
	date_of_purchase
from railway
group by date_of_purchase
order by date_of_purchase
-------------------------------------------------------------------------
-------------------------------------------------------------------------
-------------------------------------------------------------------------
---Booking Lead Time & Delay
-------------------------------------------------------------------------
------------------1-Booking Lead Time--------------------------------------------
select * from railway

select 
	count(*),
	DATEDIFF(day, date_of_purchase, date_of_journey) as booking_lead_days
from railway
group by DATEDIFF(day, date_of_purchase, date_of_journey)
order by DATEDIFF(day, date_of_purchase, date_of_journey)

------------------2-Booking Time vs Delay--------------------------------------------

-------------------------------------------------------------------------
-------------------------------------------------------------------------
-------------------------------------------------------------------------
---Extra Advanced Insights
-------------------------------------------------------------------------
------------------1-Delay by Departure Time--------------------------------------------
select * from railway

select 
	datepart(hour,Departure_Time),
	count(journey_status) as total_delayed_journey
from railway
where Journey_Status = 'Delayed' and Actual_Arrival_Time<>Arrival_Time
group by Departure_Time 
order by datepart(hour,Departure_Time)
------------------2-Morning vs Evening Trips--------------------------------------------
select 
	count(transaction_id) as total_trip,
	case 
		when cast(departure_time as time) < '12:00:00' then 'moarning trip'
		else 'evening trip' end as trip_period
from railway
group by case 
		when cast(departure_time as time) < '12:00:00' then 'moarning trip'
		else 'evening trip' end 
------------------3-Payment Method Avg Price --------------------------------------------
select 
	avg(price) as payment_method,
	payment_method,
	count(*),
	sum(price)
from railway
group by Payment_Method
------------------4-Avg Revenue Last 3 Months --------------------------------------------
 select avg(total_price),months
 from
 (
 select 
	sum(price) as total_price,
	DATEPART(MONTH, date_of_purchase) as months
from railway
WHERE DATEPART(MONTH, date_of_purchase) in (4,3,2)
group by DATEPART(MONTH, date_of_purchase)
) as sum_revenue_last_3_months
group by months

select DATEPART(MONTH, date_of_purchase)
from railway 































































































































































































