# Курсовая работа по базам данных

**Тема:** Информационная система агрегатора доставки еды  
**СУБД:** PostgreSQL 17  
**Кодировка:** UTF-8

## Быстрый запуск (через дамп)

1. Убедитесь, что PostgreSQL 17 установлен и запущен.
2. Выполните одну команду в командной строке:

   psql -v ON_ERROR_STOP=1 -f m.garchenko.sql postgres

3. База `food_delivery` создана и заполнена данными.

## Запуск через Docker (альтернативный способ)

1. Установите Docker Desktop и запустите его.
2. В корне проекта выполните:

   docker compose up -d

3. Загрузите схему и данные:

   docker exec -i food_delivery_db psql -U postgres -d food_delivery -f /dev/stdin < db/schema.sql
   docker exec -i food_delivery_db psql -U postgres -d food_delivery -f /dev/stdin < db/seed.sql

## Запуск через Makefile

Если установлен `make`, можно использовать команды:

- `make db` — поднять контейнер и загрузить схему и данные
- `make dump` — создать дамп базы
- `make check` — проверить дамп на чистом кластере
- `make down` — остановить контейнер

## Структура проекта

- `db/schema.sql` — схема БД (7 таблиц, ограничения, индексы)
- `db/seed.sql` — тестовые данные
- `m.garchenko.sql` — итоговый дамп базы
- `queries/` — 10 запросов (4 простых, 3 средних, 3 сложных)
- `docs/er.png` — ER-диаграмма
- `docs/m.garchenko.pdf` — итоговый отчёт
- `docker-compose.yml` — конфигурация PostgreSQL 17 в Docker
- `Makefile` — автоматизация запуска

## Примечание

Если команда `make` недоступна в Windows, выполните команды из Makefile вручную или установите `make` через Chocolatey (`choco install make`).