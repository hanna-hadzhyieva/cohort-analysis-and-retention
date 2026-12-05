with cleaned_users as(
select
promo_signup_flag,
user_id,
replace(
replace(
split_part (trim(signup_datetime),' ',1),'.','/'),'-','/') as cleaned_date
from project.cohort_users_raw),
parts_of_date as (
select
promo_signup_flag,
user_id,
split_part (cleaned_date, '/',1) as date_part,
split_part (cleaned_date,'/',2) as month_part,
split_part (cleaned_date,'/',3) as year_part
from cleaned_users),
prepared_users as (
select
promo_signup_flag,
user_id,
lpad (date_part,2,'0')
|| '/' ||
lpad (month_part,2,'0')
|| '/' ||
case 
	when length (year_part) = 2 then '20'|| year_part
	else year_part
end as full_date
from parts_of_date),
users_ready as (
select promo_signup_flag, 
user_id,
to_date (full_date, 'DD/MM/YYYY') as signup_date
from prepared_users
),
cleaned_events as(
select
user_id,
event_type,
replace(
replace(
split_part (trim(event_datetime),' ',1),'.','/'),'-','/') as cleaned_eventdate
from project.cohort_events_raw),
parts_of_eventdate as(
select
user_id,
event_type,
split_part (cleaned_eventdate, '/',1) as eventdate_part,
split_part (cleaned_eventdate,'/',2) as eventmonth_part,
split_part (cleaned_eventdate,'/',3) as eventyear_part
from cleaned_events),
prepared_events as(
select
user_id,
event_type,
lpad (eventdate_part,2,'0')
|| '/' ||
lpad (eventmonth_part, 2, '0')
|| '/' ||
case 
	when length (eventyear_part) = 2 then '20' || eventyear_part
	else eventyear_part
end as full_eventdate
from parts_of_eventdate),
events_ready as (
select
user_id,
event_type,
to_date (full_eventdate, 'DD/MM/YYYY') as event_date
from prepared_events),
user_activity as (
select 
ur.promo_signup_flag as promo_signup_flag,
ur.user_id as user_id,
er.event_type as event_type,
ur.signup_date as signup_date,
er.event_date as event_date,
date_trunc ('month',ur.signup_date)::date as cohort_month,
date_trunc ('month', er.event_date) :: date as activity_month
from users_ready as ur
join events_ready as er on ur.user_id = er.user_id),
cohort_activity_month as(
select 
promo_signup_flag,
user_id,
event_type,
signup_date,
cohort_month,
event_date,
activity_month,
(extract (year from activity_month)*12 + extract (month from activity_month)) 
-
(extract (year from cohort_month) *12 + extract (month from cohort_month)) as month_offset
from user_activity
where event_type is not null 
and event_date is not null 
and signup_date is not null
and event_type <> 'test event')
select 
promo_signup_flag,
cohort_month,
month_offset,
count (distinct user_id) as users_total
from cohort_activity_month
where activity_month >= date '2025-01-01'
and activity_month < date '2025-07-01'
group by 
promo_signup_flag,
cohort_month,
month_offset
order by 
promo_signup_flag,
cohort_month,
month_offset;