select 
    c.email,
    count(o.order_id) as order_count
from customer c
join orders o on c.customer_id = o.customer_id
group by c.customer_id, c.email
having count(o.order_id) > 1
order by order_count desc, c.email asc;