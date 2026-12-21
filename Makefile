.PHONY: db dump check down
 
db:
	docker compose up -d
	sleep 3
	docker exec -i food_delivery_db psql -U postgres -d food_delivery -f /dev/stdin < db/schema.sql
	docker exec -i food_delivery_db psql -U postgres -d food_delivery -f /dev/stdin < db/seed.sql

dump:
	pg_dump --no-owner --no-privileges --clean --if-exists --create -U postgres -d food_delivery -f m.garchenko.sql

check:
	psql -v ON_ERROR_STOP=1 -f m.garchenko.sql postgres

down:
	docker compose down