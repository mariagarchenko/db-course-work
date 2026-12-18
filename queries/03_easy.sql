select 
    count(*) as delivered_orders_count
from orders
where status = 'Доставлен';