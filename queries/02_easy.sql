select 
    first_name, 
    last_name, 
    transport_type, 
    rating
from courier
where transport_type in ('Вело', 'Пеший')
order by rating desc nulls last;