SHELL := /bin/bash
NVM_SH := $(HOME)/.nvm/nvm.sh
TIKTOK_VIDEO_DIR ?= $(HOME)/tiktoks

.PHONY: dev stop install build prod download help

help:
	@echo "make dev        Start backend + frontend in dev mode (Ctrl+C to stop both)"
	@echo "make stop       Kill running dev servers"
	@echo "make install    Install all dependencies"
	@echo "make build      Build frontend for production"
	@echo "make prod       Build and serve in production mode"
	@echo "make download   Download all liked TikToks to $$TIKTOK_VIDEO_DIR (~/tiktoks) (resumable, pass ARGS= for flags)"

dev:
	@source $(NVM_SH); \
	  TIKTOK_VIDEO_DIR=$(TIKTOK_VIDEO_DIR) uv run uvicorn backend.main:app --reload --port 8000 & BACKEND=$$!; \
	  until curl -sf http://localhost:8000/api/random > /dev/null 2>&1; do sleep 0.5; done; \
	  npm --prefix frontend run dev -- --open & FRONTEND=$$!; \
	  trap "kill $$BACKEND $$FRONTEND 2>/dev/null; exit 0" INT TERM; \
	  wait

stop:
	@pkill -f "uvicorn backend.main:app" 2>/dev/null && echo "Backend stopped." || echo "Backend was not running."
	@pkill -f "vite" 2>/dev/null && echo "Frontend stopped." || echo "Frontend was not running."

install:
	uv sync
	@source $(NVM_SH) && npm --prefix frontend install

build:
	@source $(NVM_SH) && npm --prefix frontend run build

prod: build
	TIKTOK_VIDEO_DIR=$(TIKTOK_VIDEO_DIR) uv run uvicorn backend.main:app --port 8000

download:
	uv run python scripts/download_tiktoks.py --output-dir $(TIKTOK_VIDEO_DIR) $(ARGS)
