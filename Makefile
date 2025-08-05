# Jekyll Container Management Makefile
# Supports both Docker and Podman

# Configuration
IMAGE_NAME := jekyll-hello-world
CONTAINER_NAME := jekyll-site
PORT := 4000

# Detect container runtime (Docker or Podman)
CONTAINER_RUNTIME := $(shell command -v podman 2>/dev/null || command -v docker 2>/dev/null)

# Colors for output
RED := \033[0;31m
GREEN := \033[0;32m
YELLOW := \033[1;33m
NC := \033[0m

# Check if container runtime is available
ifndef CONTAINER_RUNTIME
$(error Neither Docker nor Podman found. Please install one of them to use this Jekyll setup)
endif

# Default target
.PHONY: help
help: ## Show this help message
	@echo "Jekyll Container Management"
	@echo ""
	@echo "Available targets:"
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  $(GREEN)%-15s$(NC) %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ""
	@echo "Container Runtime: $(CONTAINER_RUNTIME)"
	@echo "Image Name: $(IMAGE_NAME)"
	@echo "Container Name: $(CONTAINER_NAME)"
	@echo "Port: $(PORT)"
	@echo ""
	@echo "Site will be available at: http://localhost:$(PORT)"

.PHONY: build
build: ## Build the Jekyll container image
	@echo -e "$(GREEN)[INFO]$(NC) Building Jekyll container image..."
	$(CONTAINER_RUNTIME) build -t $(IMAGE_NAME) .
	@echo -e "$(GREEN)[INFO]$(NC) Build completed successfully!"

.PHONY: run
run: stop ## Run the Jekyll development server in a container
	@echo -e "$(GREEN)[INFO]$(NC) Starting Jekyll development server..."
ifeq ($(shell basename $(CONTAINER_RUNTIME)),podman)
	$(CONTAINER_RUNTIME) run -d \
		--name $(CONTAINER_NAME) \
		-p $(PORT):4000 \
		-v "$$(pwd):/app:Z" \
		$(IMAGE_NAME)
else
	$(CONTAINER_RUNTIME) run -d \
		--name $(CONTAINER_NAME) \
		-p $(PORT):4000 \
		-v "$$(pwd):/app" \
		$(IMAGE_NAME)
endif
	@echo -e "$(GREEN)[INFO]$(NC) Jekyll server is starting..."
	@echo -e "$(GREEN)[INFO]$(NC) Site will be available at: http://localhost:$(PORT)"
	@echo -e "$(GREEN)[INFO]$(NC) Container name: $(CONTAINER_NAME)"

.PHONY: stop
stop: ## Stop and remove the Jekyll container
	@echo -e "$(GREEN)[INFO]$(NC) Stopping Jekyll container..."
	@$(CONTAINER_RUNTIME) stop $(CONTAINER_NAME) >/dev/null 2>&1 || true
	@$(CONTAINER_RUNTIME) rm $(CONTAINER_NAME) >/dev/null 2>&1 || true
	@echo -e "$(GREEN)[INFO]$(NC) Container stopped."

.PHONY: restart
restart: stop run ## Restart the Jekyll container

.PHONY: logs
logs: ## Show container logs (follow mode)
	@echo -e "$(GREEN)[INFO]$(NC) Showing Jekyll container logs..."
	$(CONTAINER_RUNTIME) logs -f $(CONTAINER_NAME)

.PHONY: shell
shell: ## Open a shell in the running container
	@echo -e "$(GREEN)[INFO]$(NC) Opening shell in Jekyll container..."
	$(CONTAINER_RUNTIME) exec -it $(CONTAINER_NAME) /bin/sh

.PHONY: status
status: ## Show container status
	@echo -e "$(GREEN)[INFO]$(NC) Container status:"
	@$(CONTAINER_RUNTIME) ps -a --filter name=$(CONTAINER_NAME) --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

.PHONY: clean
clean: stop ## Stop container and remove image
	@echo -e "$(GREEN)[INFO]$(NC) Removing Jekyll container image..."
	@$(CONTAINER_RUNTIME) rmi $(IMAGE_NAME) >/dev/null 2>&1 || true
	@echo -e "$(GREEN)[INFO]$(NC) Cleanup completed."

.PHONY: dev
dev: build run ## Build and run in one command (development workflow)
	@echo -e "$(GREEN)[INFO]$(NC) Development environment is ready!"

.PHONY: quick
quick: ## Quick start without building custom image (uses Ruby base image)
	@echo -e "$(GREEN)[INFO]$(NC) Starting quick development server..."
	@echo -e "$(GREEN)[INFO]$(NC) This will install dependencies and start Jekyll..."
	@echo -e "$(GREEN)[INFO]$(NC) Site will be available at: http://localhost:$(PORT)"
	@echo -e "$(YELLOW)[WARNING]$(NC) Press Ctrl+C to stop the server"
ifeq ($(shell basename $(CONTAINER_RUNTIME)),podman)
	$(CONTAINER_RUNTIME) run --rm -it \
		--name $(CONTAINER_NAME)-quick \
		-p $(PORT):4000 \
		-v "$$(pwd):/app:Z" \
		-w /app \
		ruby:3.2-alpine \
		sh -c "apk add --no-cache build-base git nodejs npm && bundle install && bundle exec jekyll serve --config _config.yml,_config_dev.yml --host 0.0.0.0 --port 4000 --livereload"
else
	$(CONTAINER_RUNTIME) run --rm -it \
		--name $(CONTAINER_NAME)-quick \
		-p $(PORT):4000 \
		-v "$$(pwd):/app" \
		-w /app \
		ruby:3.2-alpine \
		sh -c "apk add --no-cache build-base git nodejs npm && bundle install && bundle exec jekyll serve --host 0.0.0.0 --port 4000 --livereload"
endif

.PHONY: install
install: ## Install dependencies using container (no local Ruby needed)
	@echo -e "$(GREEN)[INFO]$(NC) Installing Jekyll dependencies using container..."
ifeq ($(shell basename $(CONTAINER_RUNTIME)),podman)
	$(CONTAINER_RUNTIME) run --rm -v "$$(pwd):/app:Z" -w /app ruby:3.2-alpine sh -c "apk add --no-cache build-base git && bundle install"
else
	$(CONTAINER_RUNTIME) run --rm -v "$$(pwd):/app" -w /app ruby:3.2-alpine sh -c "apk add --no-cache build-base git && bundle install"
endif
	@echo -e "$(GREEN)[INFO]$(NC) Dependencies installed successfully!"

.PHONY: serve
serve: ## Serve Jekyll using container (no local Ruby needed)
	@echo -e "$(GREEN)[INFO]$(NC) Starting Jekyll development server using container..."
	@echo -e "$(GREEN)[INFO]$(NC) Site will be available at: http://localhost:$(PORT)"
ifeq ($(shell basename $(CONTAINER_RUNTIME)),podman)
	$(CONTAINER_RUNTIME) run --rm -it \
		-p $(PORT):4000 \
		-v "$$(pwd):/app:Z" \
		-w /app \
		ruby:3.2-alpine \
		sh -c "apk add --no-cache build-base git nodejs npm && bundle install && bundle exec jekyll serve --host 0.0.0.0 --port 4000 --livereload"
else
	$(CONTAINER_RUNTIME) run --rm -it \
		-p $(PORT):4000 \
		-v "$$(pwd):/app" \
		-w /app \
		ruby:3.2-alpine \
		sh -c "apk add --no-cache build-base git nodejs npm && bundle install && bundle exec jekyll serve --host 0.0.0.0 --port 4000 --livereload"
endif

.PHONY: build-site
build-site: ## Build the Jekyll site using container (no local Ruby needed)
	@echo -e "$(GREEN)[INFO]$(NC) Building Jekyll site using container..."
ifeq ($(shell basename $(CONTAINER_RUNTIME)),podman)
	$(CONTAINER_RUNTIME) run --rm -v "$$(pwd):/app:Z" -w /app ruby:3.2-alpine sh -c "apk add --no-cache build-base git && bundle install && bundle exec jekyll build"
else
	$(CONTAINER_RUNTIME) run --rm -v "$$(pwd):/app" -w /app ruby:3.2-alpine sh -c "apk add --no-cache build-base git && bundle install && bundle exec jekyll build"
endif
	@echo -e "$(GREEN)[INFO]$(NC) Site built successfully in _site directory!"

.PHONY: bundle
bundle: ## Run any bundle command using container (e.g., make bundle ARGS="add jekyll-sitemap")
	@echo -e "$(GREEN)[INFO]$(NC) Running bundle command using container..."
ifeq ($(shell basename $(CONTAINER_RUNTIME)),podman)
	$(CONTAINER_RUNTIME) run --rm -it -v "$$(pwd):/app:Z" -w /app ruby:3.2-alpine sh -c "apk add --no-cache build-base git && bundle $(ARGS)"
else
	$(CONTAINER_RUNTIME) run --rm -it -v "$$(pwd):/app" -w /app ruby:3.2-alpine sh -c "apk add --no-cache build-base git && bundle $(ARGS)"
endif

.PHONY: jekyll
jekyll: ## Run any Jekyll command using container (e.g., make jekyll ARGS="new post 'My Post'")
	@echo -e "$(GREEN)[INFO]$(NC) Running Jekyll command using container..."
ifeq ($(shell basename $(CONTAINER_RUNTIME)),podman)
	$(CONTAINER_RUNTIME) run --rm -it -v "$$(pwd):/app:Z" -w /app ruby:3.2-alpine sh -c "apk add --no-cache build-base git && bundle install && bundle exec jekyll $(ARGS)"
else
	$(CONTAINER_RUNTIME) run --rm -it -v "$$(pwd):/app" -w /app ruby:3.2-alpine sh -c "apk add --no-cache build-base git && bundle install && bundle exec jekyll $(ARGS)"
endif

# Quick commands
.PHONY: up down
up: run ## Alias for 'run'
down: stop ## Alias for 'stop'
