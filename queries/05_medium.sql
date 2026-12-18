select 
    o.order_id, 
    o.order_time, 
    o.total_amount, 
    o.status
from orders o
join courier c on o.courier_id = c.courier_id
where c.first_name = 'Максим'
order by o.order_time desc;