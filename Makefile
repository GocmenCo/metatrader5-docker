VENV = .venv
PYTHON = $(VENV)/bin/python
UV = uv

# Create a virtual environment, install tools, install dependencies.
init: init-venv install-dependencies

# Create a virtual environment
init-venv:
		$(UV) venv $(VENV)

# Activate the virtual environment
activate:
		@echo "\n\n# >>> MAKE CANNOT ACTIVATE VIRTUAL ENVIRONMENT, RUN:\n"
		@echo "For MacOS: "
		@echo "source $(VENV)/bin/activate"
		@echo "\n"
		@echo "For Windows: "
		@echo "$(VENV)\Scripts\activate"
		@echo "\n"

# Install dependencies
install-dependencies:
		$(UV) sync

.PHONY: activate install-dependencies
