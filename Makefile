# Root Makefile — build / push workspace images to GHCR
#
# Setup:
#   cp .env.example .env   # then set GITHUB_USER
#
# Examples:
#   make help
#   make stm32              # build ghcr.io/$GITHUB_USER/stm32-workspace:$IMAGE_VERSION
#   make build STACK=esp32
#   make push-stm32
#   make build-all
#   make push-all
#   make login
#   make sync-org           # replace ORG → $GITHUB_USER in template-* files

.DEFAULT_GOAL := help

ifneq (,$(wildcard .env))
  include .env
  export
endif

GITHUB_USER   ?= YOUR_GITHUB_USER
IMAGE_VERSION ?= 0.1.0
REGISTRY      ?= ghcr.io

IMAGES_DIR := embedded-images
STACKS     := base stm32 esp32 pico zephyr yocto

# Map stack → image name
image_name = $(if $(filter base,$1),embedded-base,$1-workspace)

# Full image ref: ghcr.io/user/stm32-workspace:0.1.0
image_ref  = $(REGISTRY)/$(GITHUB_USER)/$(call image_name,$1):$(IMAGE_VERSION)

.PHONY: help check-user login build build-all push push-all sync-org \
        base stm32 esp32 pico zephyr yocto \
        push-base push-stm32 push-esp32 push-pico push-zephyr push-yocto \
        prune images-df \
        $(addprefix build-,$(STACKS)) $(addprefix push-,$(STACKS))

help:
	@echo "Embedded image factory (GITHUB_USER=$(GITHUB_USER) IMAGE_VERSION=$(IMAGE_VERSION))"
	@echo ""
	@echo "  make stm32 | esp32 | pico | zephyr | yocto | base"
	@echo "  make build STACK=<name>     # same as make <name>"
	@echo "  make build-all              # all stacks"
	@echo "  make push-stm32 | push STACK=stm32"
	@echo "  make push-all"
	@echo "  make login                  # docker login to $(REGISTRY)"
	@echo "  make sync-org               # ORG → $(GITHUB_USER) in template-*"
	@echo "  make images-df              # list factory/overlays + disk use"
	@echo "  make prune                  # remove dangling images only (safe)"
	@echo ""
	@echo "Config: .env  (from .env.example)"
	@echo "Cleanup guide: README.md → Disk cleanup"

check-user:
	@if [ -z "$(GITHUB_USER)" ] || [ "$(GITHUB_USER)" = "YOUR_GITHUB_USER" ] || [ "$(GITHUB_USER)" = "ORG" ]; then \
		echo "Set GITHUB_USER in .env (see .env.example)"; exit 1; \
	fi

login: check-user
	@echo "Logging into $(REGISTRY) as $(GITHUB_USER)…"
	@if [ -n "$${GHCR_TOKEN:-$${GITHUB_TOKEN:-}}" ]; then \
		echo "$${GHCR_TOKEN:-$$GITHUB_TOKEN}" | docker login $(REGISTRY) -u $(GITHUB_USER) --password-stdin; \
	else \
		echo ""; \
		echo "Password prompt = Personal Access Token, NOT your GitHub password."; \
		echo "Create at: https://github.com/settings/tokens"; \
		echo "  Classic PAT scopes: write:packages, read:packages, (repo if private)"; \
		echo "Or put GHCR_TOKEN=ghp_… in .env and re-run: make login"; \
		echo ""; \
		docker login $(REGISTRY) -u $(GITHUB_USER); \
	fi

# Generic: make build STACK=stm32
build: check-user
	@test -n "$(STACK)" || (echo "Usage: make build STACK=stm32"; exit 1)
	@test -d "$(IMAGES_DIR)/$(STACK)" || (echo "Unknown stack: $(STACK)"; exit 1)
	@echo "Building $(call image_ref,$(STACK))"
	docker build \
		--build-context common="$(IMAGES_DIR)/common" \
		-t "$(call image_ref,$(STACK))" \
		-t "$(REGISTRY)/$(GITHUB_USER)/$(call image_name,$(STACK)):latest" \
		"$(IMAGES_DIR)/$(STACK)"

# Shortcuts: make stm32
base stm32 esp32 pico zephyr yocto:
	@$(MAKE) --no-print-directory build STACK=$@

build-all: check-user
	@for s in $(STACKS); do $(MAKE) --no-print-directory build STACK=$$s || exit 1; done

# Generic push
push: check-user
	@test -n "$(STACK)" || (echo "Usage: make push STACK=stm32"; exit 1)
	@echo "Pushing $(call image_ref,$(STACK))"
	docker push "$(call image_ref,$(STACK))"
	docker push "$(REGISTRY)/$(GITHUB_USER)/$(call image_name,$(STACK)):latest"

push-base push-stm32 push-esp32 push-pico push-zephyr push-yocto:
	@$(MAKE) --no-print-directory push STACK=$(patsubst push-%,%,$@)

push-all: check-user
	@for s in $(STACKS); do $(MAKE) --no-print-directory push STACK=$$s || exit 1; done

# Build then push one stack: make release STACK=stm32
release: check-user
	@test -n "$(STACK)" || (echo "Usage: make release STACK=stm32"; exit 1)
	@$(MAKE) --no-print-directory build STACK=$(STACK)
	@$(MAKE) --no-print-directory push STACK=$(STACK)

# Replace placeholder ORG in templates with your user (idempotent-ish)
sync-org: check-user
	@echo "Replacing ORG → $(GITHUB_USER) in template-* …"
	@find template-stm32 template-esp32 template-pico template-zephyr template-yocto \
		-type f \( -name 'Dockerfile' -o -name 'docker-compose.yml' -o -name '*.md' -o -name 'devcontainer.json' \) \
		-exec grep -l 'ORG' {} \; 2>/dev/null | while read -r f; do \
			sed -i 's|ghcr\.io/ORG/|ghcr.io/$(GITHUB_USER)/|g; s|/ORG/|/$(GITHUB_USER)/|g' "$$f"; \
			echo "  updated $$f"; \
		done
	@echo "Done. Commit changes inside each template submodule if needed."

# Safe: dangling layers only. Does not remove tagged factory images or overlays still referenced.
prune:
	@echo "Pruning dangling images…"
	docker image prune -f
	@echo "Done. For project overlays / factory images see README.md → Disk cleanup."

images-df:
	@echo "=== Factory images ($(REGISTRY)/$(GITHUB_USER)/) ==="
	@docker images "$(REGISTRY)/$(GITHUB_USER)/*" || true
	@echo ""
	@echo "=== Local overlays (*-overlay) ==="
	@docker images --format 'table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}' | \
		awk 'NR==1 || /overlay/' || true
	@echo ""
	@docker system df
