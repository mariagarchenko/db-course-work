# Курсовая работа по базам данных

**Тема:** Информационная система агрегатора доставки еды  
**СУБД:** PostgreSQL 17  
**Кодировка:** UTF-8

## Быстрый запуск (через дамп)

1. Убедитесь, что PostgreSQL 17 установлен и запущен.
2. Выполните одну команду в командной строке:

   psql -v ON_ERROR_STOP=1 -f food_delivery_dump.sql postgres

3. База `food_delivery` создана и заполнена данными.

## Альтернативный запуск (через Docker)

1. Установите Docker.
2. Выполните:

   docker compose up -d

3. Затем загрузите схему и данные:

   docker exec -i food_delivery_db psql -U postgres -d food_delivery -f /dev/stdin < db/schema.sql
   docker exec -i food_delivery_db psql -U postgres -d food_delivery -f /dev/stdin < db/seed.sql

## Структура проекта

- `schema.sql` — схема БД (7 таблиц, ограничения, индексы)
- `seed.sql` — тестовые данные
- `food_delivery_dump.sql` — итоговый дамп базы
- `queries/` — 10 запросов (4 простых, 3 средних, 3 сложных)
- `docs/report.pdf` — итоговый отчёт