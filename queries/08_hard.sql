select 
    c.first_name,
    c.last_name,
    count(o.order_id) as delivered_count,
    rank() over (order by count(o.order_id) desc) as courier_rank
from courier c
join orders o on c.courier_id = o.courier_id
where o.status = 'Доставлен'
group by c.courier_id, c.first_name, c.last_name
order by courier_rank, c.last_name asc;