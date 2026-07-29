COMPOSE = docker compose -f srcs/docker-compose.yml
DATA_PATH = $(HOME)/data

all:
	@mkdir -p $(DATA_PATH)/wordpress $(DATA_PATH)/mariadb
	@$(COMPOSE) up -d --build

up: all

down:
	@$(COMPOSE) down

logs:
	@$(COMPOSE) logs -f

ps:
	@$(COMPOSE) ps

clean: down

fclean:
	@$(COMPOSE) down -v
	@docker system prune -af
	@sudo rm -rf $(DATA_PATH)
	@echo "Cleaned all containers, networks, volumes, images, and data folders."

re: fclean all