select 
    name, 
    rating
from restaurant
where rating > 4.5
order by rating desc, name asc;