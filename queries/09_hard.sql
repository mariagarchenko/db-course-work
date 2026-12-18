with daily_revenue as (
    select 
        date(order_time) as order_date,
        sum(total_amount) as day_amount
    from orders
    where status != 'Отменен'
    group by date(order_time)
)
select 
    order_date,
    day_amount,
    sum(day_amount) over (order by order_date) as running_total
from daily_revenue
order by order_date;