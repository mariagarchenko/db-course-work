-- Подключаем расширение для работы с периодами (EXCLUDE)
create extension if not exists btree_gist;

-- 1. Таблица клиентов
create table customer (
    customer_id bigint generated always as identity primary key,
    first_name  text not null,
    last_name   text not null,
    email       text not null,
    phone       text,
    bonus_balance numeric(12, 2) not null default 0,
    
    constraint uq_customer_email unique (email),
    constraint ck_customer_bonus check (bonus_balance >= 0),
    constraint ck_customer_email_format check (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

-- 2. Таблица ресторанов
create table restaurant (
    restaurant_id bigint generated always as identity primary key,
    name          text not null,
    address       text not null,
    cuisine_type  text,
    rating        numeric(3, 1) not null default 0,
    
    constraint ck_restaurant_rating check (rating between 0 and 5)
);

-- 3. Таблица курьеров
create table courier (
    courier_id    bigint generated always as identity primary key,
    first_name    text not null,
    last_name     text not null,
    phone         text not null,
    transport_type text not null,
    rating        numeric(3, 1) default null,
    
    constraint ck_courier_transport check (transport_type in ('Авто', 'Вело', 'Пеший')),
    constraint ck_courier_rating check (rating between 0 and 5)
);

-- 4. Таблица блюд (с jsonb)
create table dish (
    dish_id       bigint generated always as identity primary key,
    restaurant_id bigint not null,
    name          text not null,
    price         numeric(12, 2) not null,
    weight_grams  integer not null,
    details       jsonb not null default '{}'::jsonb,
    
    constraint fk_dish_restaurant foreign key (restaurant_id) 
        references restaurant (restaurant_id) on delete cascade on update cascade,
    constraint ck_dish_price check (price > 0),
    constraint ck_dish_weight check (weight_grams >= 0)
);
create index ix_dish_restaurant_id on dish (restaurant_id);
create index ix_dish_details_gin on dish using gin (details);

-- 5. Таблица заказов
create table orders (
    order_id      bigint generated always as identity primary key,
    customer_id   bigint not null,
    courier_id    bigint default null,
    order_time    timestamptz not null default now(),
    status        text not null default 'Новый',
    total_amount  numeric(12, 2) not null default 0,
    delivery_address text not null,
    
    constraint fk_orders_customer foreign key (customer_id) 
        references customer (customer_id) on delete restrict on update cascade,
    constraint fk_orders_courier foreign key (courier_id) 
        references courier (courier_id) on delete set null on update cascade,
    constraint ck_orders_status check (status in ('Новый', 'В пути', 'Доставлен', 'Отменен')),
    constraint ck_orders_amount check (total_amount >= 0)
);
create index ix_orders_customer_id on orders (customer_id);
create index ix_orders_courier_id on orders (courier_id);

-- 6. Таблица состава заказа (M:N)
create table order_item (
    order_id      bigint not null,
    dish_id       bigint not null,
    quantity      integer not null default 1,
    
    primary key (order_id, dish_id),
    
    constraint fk_order_item_order foreign key (order_id) 
        references orders (order_id) on delete cascade on update cascade,
    constraint fk_order_item_dish foreign key (dish_id) 
        references dish (dish_id) on delete restrict on update cascade,
    constraint ck_order_item_quantity check (quantity > 0)
);
create index ix_order_item_dish_id on order_item (dish_id);

-- 7. Таблица смен курьеров (с магией EXCLUDE)
create table courier_shift (
    shift_id   bigint generated always as identity primary key,
    courier_id bigint not null,
    period     tstzrange not null,
    
    constraint fk_shift_courier foreign key (courier_id) 
        references courier (courier_id) on delete cascade on update cascade,
    constraint ck_shift_period check (not isempty(period) and lower_inc(period) and not upper_inc(period)),
    constraint ex_shift_no_overlap exclude using gist (courier_id with =, period with &&)
);
create index ix_courier_shift_courier_id on courier_shift (courier_id);