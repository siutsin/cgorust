.PHONY: help run test stop clean

PID_FILE := .server.pid
PORT := 8080

help:
	@echo "Available targets:"
	@echo "  run   - Start the server in the background"
	@echo "  test  - Run the server, test it, and stop it"
	@echo "  stop  - Stop the running server"
	@echo "  clean - Stop server and clean up"

run:
	@echo "Starting server..."
	@buck2 run //go:app > /dev/null 2>&1 & echo $$! > $(PID_FILE)
	@echo "Server started with PID $$(cat $(PID_FILE))"
	@echo "Waiting for server to be ready..."
	@for i in $$(seq 1 30); do \
		curl -s http://localhost:$(PORT)/add > /dev/null 2>&1 && echo "Server ready at http://localhost:$(PORT)" && exit 0; \
		sleep 1; \
	done; \
	echo "Server did not become ready in time"; exit 1

test: run
	@echo "Testing server..."
	@curl -s http://localhost:$(PORT)/add
	@$(MAKE) stop

stop:
	@if [ -f $(PID_FILE) ]; then \
		PID=$$(cat $(PID_FILE)); \
		echo "Stopping server (PID $$PID)..."; \
		kill $$PID 2>/dev/null || true; \
		rm -f $(PID_FILE); \
		echo "Server stopped"; \
	else \
		echo "No PID file found. Server may not be running."; \
	fi

clean: stop
	@echo "Cleaned up"
