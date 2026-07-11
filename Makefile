NAME = inception

all: up

setup:
	@bash srcs/requirements/tools/setup.sh

up: setup
	@mkdir -p /home/$(USER)/data/mariadb
	@mkdir -p /home/$(USER)/data/wordpress
	docker compose -f ./srcs/docker-compose.yml up --build -d

down:
	docker compose -f ./srcs/docker-compose.yml down

clean:
	@docker compose -f ./srcs/docker-compose.yml down -v --rmi all 2>/dev/null || true
	@sudo rm -rf /home/$(USER)/data/mariadb /home/$(USER)/data/wordpress

re: clean up

.PHONY: all setup up down clean re