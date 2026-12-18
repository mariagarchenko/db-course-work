--
-- PostgreSQL database dump
--

\restrict 4vyaOpemnqZlZh9eyihCkuwXpZhEjc26N8gTNKRXw57zqNolkMp5TZYwEkKhUi2

-- Dumped from database version 17.11
-- Dumped by pg_dump version 17.11

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP DATABASE IF EXISTS food_delivery;
--
-- Name: food_delivery; Type: DATABASE; Schema: -; Owner: -
--

CREATE DATABASE food_delivery WITH TEMPLATE = template0 ENCODING = 'UTF8' LOCALE_PROVIDER = libc LOCALE = 'Russian_Russia.1251';


\unrestrict 4vyaOpemnqZlZh9eyihCkuwXpZhEjc26N8gTNKRXw57zqNolkMp5TZYwEkKhUi2
\connect food_delivery
\restrict 4vyaOpemnqZlZh9eyihCkuwXpZhEjc26N8gTNKRXw57zqNolkMp5TZYwEkKhUi2

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

-- *not* creating schema, since initdb creates it


--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA public IS '';


--
-- Name: btree_gist; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;


--
-- Name: EXTENSION btree_gist; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION btree_gist IS 'support for indexing common datatypes in GiST';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: courier; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.courier (
    courier_id bigint NOT NULL,
    first_name text NOT NULL,
    last_name text NOT NULL,
    phone text NOT NULL,
    transport_type text NOT NULL,
    rating numeric(3,1) DEFAULT NULL::numeric,
    CONSTRAINT ck_courier_rating CHECK (((rating >= (0)::numeric) AND (rating <= (5)::numeric))),
    CONSTRAINT ck_courier_transport CHECK ((transport_type = ANY (ARRAY['Авто'::text, 'Вело'::text, 'Пеший'::text])))
);


--
-- Name: courier_courier_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.courier ALTER COLUMN courier_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.courier_courier_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: courier_shift; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.courier_shift (
    shift_id bigint NOT NULL,
    courier_id bigint NOT NULL,
    period tstzrange NOT NULL,
    CONSTRAINT ck_shift_period CHECK (((NOT isempty(period)) AND lower_inc(period) AND (NOT upper_inc(period))))
);


--
-- Name: courier_shift_shift_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.courier_shift ALTER COLUMN shift_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.courier_shift_shift_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: customer; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customer (
    customer_id bigint NOT NULL,
    first_name text NOT NULL,
    last_name text NOT NULL,
    email text NOT NULL,
    phone text,
    bonus_balance numeric(12,2) DEFAULT 0 NOT NULL,
    CONSTRAINT ck_customer_bonus CHECK ((bonus_balance >= (0)::numeric)),
    CONSTRAINT ck_customer_email_format CHECK ((email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'::text))
);


--
-- Name: customer_customer_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.customer ALTER COLUMN customer_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.customer_customer_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: dish; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dish (
    dish_id bigint NOT NULL,
    restaurant_id bigint NOT NULL,
    name text NOT NULL,
    price numeric(12,2) NOT NULL,
    weight_grams integer NOT NULL,
    details jsonb DEFAULT '{}'::jsonb NOT NULL,
    CONSTRAINT ck_dish_price CHECK ((price > (0)::numeric)),
    CONSTRAINT ck_dish_weight CHECK ((weight_grams >= 0))
);


--
-- Name: dish_dish_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.dish ALTER COLUMN dish_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.dish_dish_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: order_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.order_item (
    order_id bigint NOT NULL,
    dish_id bigint NOT NULL,
    quantity integer DEFAULT 1 NOT NULL,
    CONSTRAINT ck_order_item_quantity CHECK ((quantity > 0))
);


--
-- Name: orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.orders (
    order_id bigint NOT NULL,
    customer_id bigint NOT NULL,
    courier_id bigint,
    order_time timestamp with time zone DEFAULT now() NOT NULL,
    status text DEFAULT 'Новый'::text NOT NULL,
    total_amount numeric(12,2) DEFAULT 0 NOT NULL,
    delivery_address text NOT NULL,
    CONSTRAINT ck_orders_amount CHECK ((total_amount >= (0)::numeric)),
    CONSTRAINT ck_orders_status CHECK ((status = ANY (ARRAY['Новый'::text, 'В пути'::text, 'Доставлен'::text, 'Отменен'::text])))
);


--
-- Name: orders_order_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.orders ALTER COLUMN order_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.orders_order_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: restaurant; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.restaurant (
    restaurant_id bigint NOT NULL,
    name text NOT NULL,
    address text NOT NULL,
    cuisine_type text,
    rating numeric(3,1) DEFAULT 0 NOT NULL,
    CONSTRAINT ck_restaurant_rating CHECK (((rating >= (0)::numeric) AND (rating <= (5)::numeric)))
);


--
-- Name: restaurant_restaurant_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.restaurant ALTER COLUMN restaurant_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.restaurant_restaurant_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: courier; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.courier (courier_id, first_name, last_name, phone, transport_type, rating) FROM stdin;
1	Максим	Иванов	+79991110000	Авто	4.9
2	Егор	Смирнов	+79992220000	Вело	4.7
3	Кирилл	Кузнецов	+79993330000	Пеший	4.2
4	Светлана	Попова	+79994440000	Авто	5.0
5	Артем	Соколов	+79995550000	Вело	3.5
6	Денис	Лебедев	+79996660000	Авто	\N
7	Наталья	Козлова	+79997770000	Пеший	4.8
8	Илья	Морозов	+79998880000	Вело	4.0
\.


--
-- Data for Name: courier_shift; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.courier_shift (shift_id, courier_id, period) FROM stdin;
1	1	["2026-12-10 09:00:00+02","2026-12-10 17:00:00+02")
2	2	["2026-12-10 13:00:00+02","2026-12-10 21:00:00+02")
3	3	["2026-12-10 07:00:00+02","2026-12-10 15:00:00+02")
4	4	["2026-12-11 09:00:00+02","2026-12-11 17:00:00+02")
5	5	["2026-12-11 11:00:00+02","2026-12-11 19:00:00+02")
6	1	["2026-12-12 08:00:00+02","2026-12-12 16:00:00+02")
7	6	["2026-12-12 14:00:00+02","2026-12-12 22:00:00+02")
8	2	["2026-12-13 09:00:00+02","2026-12-13 17:00:00+02")
\.


--
-- Data for Name: customer; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.customer (customer_id, first_name, last_name, email, phone, bonus_balance) FROM stdin;
1	Иван	Петров	ivan@mail.ru	+79991112233	150.00
2	Анна	Смирнова	anna@mail.ru	+79992223344	0.00
3	Дмитрий	Сидоров	sidorov@yandex.ru	+79993334455	500.00
4	Елена	Попова	elena@mail.ru	+79994445566	120.00
5	Алексей	Козлов	alex@mail.ru	+79995556677	50.00
6	Ольга	Лебедева	olga@mail.ru	\N	300.00
7	Сергей	Новиков	novikov@gmail.com	+79997778899	0.00
8	Татьяна	Морозова	moroz@mail.ru	+79998889900	1000.00
9	Иван	Петров	ivan_duplicate@mail.ru	+79991112233	150.00
10	Мария	Волкова	volkova@bk.ru	+79990001122	75.00
11	Андрей	Соколов	sokol@mail.ru	+79991113344	250.00
12	Екатерина	Павлова	pavlova@mail.ru	+79992224455	400.00
\.


--
-- Data for Name: dish; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.dish (dish_id, restaurant_id, name, price, weight_grams, details) FROM stdin;
1	1	Чизбургер	250.00	200	{"калории": 500, "вегетарианское": false}
2	1	Картофель фри	150.00	150	{"калории": 300, "вегетарианское": true}
3	2	Филадельфия	450.00	250	{"калории": 400, "вегетарианское": false}
4	2	Мисо суп	200.00	300	{"калории": 150, "вегетарианское": true}
5	3	Пепперони	500.00	450	{"калории": 800, "вегетарианское": false}
6	3	Маргарита	400.00	400	{"калории": 600, "вегетарианское": true}
7	4	Том Ям	550.00	350	{"калории": 200, "острота": "высокая", "вегетарианское": false}
8	5	Латте	180.00	0	{"калории": 120, "вегетарианское": true}
9	5	Круассан	120.00	80	{"калории": 250, "вегетарианское": true}
10	6	Шаурма классик	200.00	300	{"калории": 600, "вегетарианское": false}
11	8	Борщ	300.00	400	{"калории": 350, "вегетарианское": false}
12	9	Паста Карбонара	480.00	350	{"калории": 700, "вегетарианское": false}
13	3	Кола	100.00	0	{"калории": 42, "вегетарианское": true}
14	1	Двойной чизбургер	380.00	350	{"калории": 900, "вегетарианское": false}
\.


--
-- Data for Name: order_item; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.order_item (order_id, dish_id, quantity) FROM stdin;
1	1	2
1	2	1
2	3	1
3	14	2
3	13	1
4	5	1
5	10	1
6	6	1
6	4	1
7	10	1
8	12	1
8	13	2
9	12	1
10	1	1
10	2	2
11	11	1
12	1	1
13	5	1
14	7	1
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.orders (order_id, customer_id, courier_id, order_time, status, total_amount, delivery_address) FROM stdin;
1	1	1	2026-12-10 11:30:00+02	Доставлен	600.00	ул. Ленина, 10, кв. 5
2	2	2	2026-12-10 12:00:00+02	Доставлен	450.00	ул. Пушкина, 2
3	3	3	2026-12-10 17:15:00+02	Доставлен	900.00	пр. Мира, 15
4	4	1	2026-12-11 09:00:00+02	Отменен	0.00	ул. Гагарина, 7
5	5	5	2026-12-11 10:30:00+02	Доставлен	350.00	ул. Чехова, 3
6	6	\N	2026-12-11 11:00:00+02	В пути	600.00	ул. Пушкина, 2
7	7	2	2026-12-12 07:45:00+02	Доставлен	200.00	ул. Лермонтова, 12
8	8	4	2026-12-12 08:15:00+02	Доставлен	1200.00	ул. Ленина, 10, кв. 6
9	10	7	2026-12-12 13:00:00+02	Доставлен	480.00	ул. Свободы, 4
10	11	1	2026-12-13 18:30:00+02	В пути	780.00	ул. Мира, 8
11	12	8	2026-12-13 19:00:00+02	Доставлен	300.00	ул. Гагарина, 14
12	1	2	2026-12-14 11:10:00+02	Доставлен	250.00	ул. Ленина, 10, кв. 5
13	3	3	2026-12-14 12:40:00+02	Доставлен	700.00	пр. Мира, 15
14	6	4	2026-12-14 17:20:00+02	Доставлен	550.00	ул. Пушкина, 2
15	5	\N	2026-12-15 08:00:00+02	Новый	150.00	ул. Чехова, 3
\.


--
-- Data for Name: restaurant; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.restaurant (restaurant_id, name, address, cuisine_type, rating) FROM stdin;
1	Вкусная точка	ул. Садовая, 1	Бургеры	4.8
2	Суши Мастер	пр. Невский, 20	Суши	4.5
3	Пицца Рим	ул. Итальянская, 5	Пицца	4.9
4	Тайская кухня	ул. Восточная, 7	Тайская	4.2
5	Кофейня №1	ул. Центральная, 2	Кофе	5.0
6	Шаурма 24	пр. Ленина, 55	Шаурма	3.8
7	Новая Звезда	ул. Новая, 1	\N	0.0
8	Борщ и Сало	ул. Киевская, 10	Украинская	4.7
9	Итальянский дворик	ул. Пушкина, 8	Итальянская	4.6
\.


--
-- Name: courier_courier_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.courier_courier_id_seq', 8, true);


--
-- Name: courier_shift_shift_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.courier_shift_shift_id_seq', 8, true);


--
-- Name: customer_customer_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.customer_customer_id_seq', 12, true);


--
-- Name: dish_dish_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.dish_dish_id_seq', 14, true);


--
-- Name: orders_order_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.orders_order_id_seq', 15, true);


--
-- Name: restaurant_restaurant_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.restaurant_restaurant_id_seq', 9, true);


--
-- Name: courier courier_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.courier
    ADD CONSTRAINT courier_pkey PRIMARY KEY (courier_id);


--
-- Name: courier_shift courier_shift_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.courier_shift
    ADD CONSTRAINT courier_shift_pkey PRIMARY KEY (shift_id);


--
-- Name: customer customer_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT customer_pkey PRIMARY KEY (customer_id);


--
-- Name: dish dish_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dish
    ADD CONSTRAINT dish_pkey PRIMARY KEY (dish_id);


--
-- Name: courier_shift ex_shift_no_overlap; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.courier_shift
    ADD CONSTRAINT ex_shift_no_overlap EXCLUDE USING gist (courier_id WITH =, period WITH &&);


--
-- Name: order_item order_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT order_item_pkey PRIMARY KEY (order_id, dish_id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (order_id);


--
-- Name: restaurant restaurant_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.restaurant
    ADD CONSTRAINT restaurant_pkey PRIMARY KEY (restaurant_id);


--
-- Name: customer uq_customer_email; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer
    ADD CONSTRAINT uq_customer_email UNIQUE (email);


--
-- Name: ix_courier_shift_courier_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_courier_shift_courier_id ON public.courier_shift USING btree (courier_id);


--
-- Name: ix_dish_details_gin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_dish_details_gin ON public.dish USING gin (details);


--
-- Name: ix_dish_restaurant_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_dish_restaurant_id ON public.dish USING btree (restaurant_id);


--
-- Name: ix_order_item_dish_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_order_item_dish_id ON public.order_item USING btree (dish_id);


--
-- Name: ix_orders_courier_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_orders_courier_id ON public.orders USING btree (courier_id);


--
-- Name: ix_orders_customer_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_orders_customer_id ON public.orders USING btree (customer_id);


--
-- Name: ix_orders_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_orders_status ON public.orders USING btree (status);


--
-- Name: dish fk_dish_restaurant; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dish
    ADD CONSTRAINT fk_dish_restaurant FOREIGN KEY (restaurant_id) REFERENCES public.restaurant(restaurant_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: order_item fk_order_item_dish; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT fk_order_item_dish FOREIGN KEY (dish_id) REFERENCES public.dish(dish_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: order_item fk_order_item_order; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.order_item
    ADD CONSTRAINT fk_order_item_order FOREIGN KEY (order_id) REFERENCES public.orders(order_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: orders fk_orders_courier; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT fk_orders_courier FOREIGN KEY (courier_id) REFERENCES public.courier(courier_id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: orders fk_orders_customer; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES public.customer(customer_id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: courier_shift fk_shift_courier; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.courier_shift
    ADD CONSTRAINT fk_shift_courier FOREIGN KEY (courier_id) REFERENCES public.courier(courier_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict 4vyaOpemnqZlZh9eyihCkuwXpZhEjc26N8gTNKRXw57zqNolkMp5TZYwEkKhUi2

