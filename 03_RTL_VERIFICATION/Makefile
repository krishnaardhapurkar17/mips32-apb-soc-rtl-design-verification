VENV ?= $(HOME)/rtl_portfolio_venv
PYTHON := $(VENV)/bin/python3
MAKE ?= make

.PHONY: install unit cpu apb integrated fault-injection regression

install:
	python3 -m venv $(VENV)
	$(PYTHON) -m pip install -r requirements.txt

unit:
	mkdir -p results
	$(PYTHON) -m pytest -q --junitxml=results/python_model_results.xml

cpu:
	$(MAKE) -C cocotb_cpu SIM=icarus

apb:
	$(MAKE) -C cocotb_apb SIM=icarus

integrated:
	$(MAKE) -C ../04_INTEGRATED_SOC test

fault-injection:
	$(PYTHON) run_fault_injection.py

regression: unit cpu apb integrated fault-injection
