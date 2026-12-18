select 
    c.email,
    round(avg(o.total_amount), 2) as avg_check
from customer c
join orders o on c.customer_id = o.customer_id
where o.status != 'Отменен'
group by c.customer_id, c.email
having avg(o.total_amount) > (
    select avg(total_amount) 
    from orders 
    where status != 'Отменен'
)
order by avg_check desc;