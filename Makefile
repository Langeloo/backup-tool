.PHONY: help build run-mongo run-postgres run-all clean

# Variables
IMAGE_NAME ?= backup-tool
IMAGE_TAG ?= latest
FULL_IMAGE ?= $(IMAGE_NAME):$(IMAGE_TAG)

# Colores para output
GREEN := \033[0;32m
YELLOW := \033[0;33m
NC := \033[0m # No Color

help: ## Muestra esta ayuda
	@echo "$(GREEN)Comandos disponibles:$(NC)"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "$(YELLOW)%-20s$(NC) %s\n", $$1, $$2}'

build: ## Construye la imagen Docker
	@echo "$(GREEN)Construyendo imagen $(FULL_IMAGE)...$(NC)"
	docker build -t $(FULL_IMAGE) backups/
	@echo "$(GREEN)✓ Imagen construida exitosamente$(NC)"

run-mongo: ## Ejecuta backup de MongoDB (requiere variables de entorno)
	@echo "$(GREEN)Ejecutando backup de MongoDB...$(NC)"
	docker run --network host \
		-e BACKUP_TYPE=mongo \
		-e MONGO_HOST=$(MONGO_HOST) \
		-e MONGO_USER=$(MONGO_USER) \
		-e MONGO_PASSWORD=$(MONGO_PASSWORD) \
		-e MONGO_DB=$(MONGO_DB) \
		-e MONGO_AUTH_DB=$(MONGO_AUTH_DB) \
		-e S3_BUCKET=$(S3_BUCKET) \
		-e S3_DIRECTORY=$(S3_DIRECTORY) \
		-e S3_ACCESS_KEY=$(S3_ACCESS_KEY) \
		-e S3_SECRET_KEY=$(S3_SECRET_KEY) \
		-v $(BACKUP_DIR)/mongo:/backup \
		$(FULL_IMAGE)

run-postgres: ## Ejecuta backup de PostgreSQL (requiere variables de entorno)
	@echo "$(GREEN)Ejecutando backup de PostgreSQL...$(NC)"
	docker run --network host \
		-e BACKUP_TYPE=postgres \
		-e PGHOST=$(PGHOST) \
		-e PGPORT=$(PGPORT) \
		-e PGUSER=$(PGUSER) \
		-e PGPASSWORD=$(PGPASSWORD) \
		-e PGDATABASE=$(PGDATABASE) \
		-e S3_BUCKET=$(S3_BUCKET) \
		-e S3_DIRECTORY=$(S3_DIRECTORY) \
		-e S3_ACCESS_KEY=$(S3_ACCESS_KEY) \
		-e S3_SECRET_KEY=$(S3_SECRET_KEY) \
		-v $(BACKUP_DIR)/postgres:/backup \
		$(FULL_IMAGE)

run-all: ## Ejecuta backups de MongoDB y PostgreSQL (requiere variables de entorno)
	@echo "$(GREEN)Ejecutando backups de MongoDB y PostgreSQL...$(NC)"
	docker run --network host \
		-e BACKUP_TYPE=all \
		-e MONGO_HOST=$(MONGO_HOST) \
		-e MONGO_USER=$(MONGO_USER) \
		-e MONGO_PASSWORD=$(MONGO_PASSWORD) \
		-e MONGO_DB=$(MONGO_DB) \
		-e MONGO_AUTH_DB=$(MONGO_AUTH_DB) \
		-e PGHOST=$(PGHOST) \
		-e PGPORT=$(PGPORT) \
		-e PGUSER=$(PGUSER) \
		-e PGPASSWORD=$(PGPASSWORD) \
		-e PGDATABASE=$(PGDATABASE) \
		-e S3_BUCKET=$(S3_BUCKET) \
		-e S3_DIRECTORY=$(S3_DIRECTORY) \
		-e S3_ACCESS_KEY=$(S3_ACCESS_KEY) \
		-e S3_SECRET_KEY=$(S3_SECRET_KEY) \
		-v $(BACKUP_DIR):/backup \
		$(FULL_IMAGE)

clean: ## Elimina contenedores e imagen Docker
	@echo "$(GREEN)Limpiando contenedores e imagen...$(NC)"
	docker ps -a | grep $(IMAGE_NAME) | awk '{print $$1}' | xargs -r docker rm -f
	docker rmi -f $(FULL_IMAGE) 2>/dev/null || true
	@echo "$(GREEN)✓ Limpieza completada$(NC)"

.DEFAULT_GOAL := help
