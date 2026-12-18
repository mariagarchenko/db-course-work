select 
    r.name as restaurant_name,
    sum(oi.quantity * d.price) as total_revenue
from restaurant r
join dish d on r.restaurant_id = d.restaurant_id
join order_item oi on d.dish_id = oi.dish_id
join orders o on oi.order_id = o.order_id
where o.status != 'Отменен' -- Не считаем выручку по отмененным заказам
group by r.restaurant_id, r.name
order by total_revenue desc;