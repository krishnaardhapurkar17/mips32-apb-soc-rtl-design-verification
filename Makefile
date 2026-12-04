PYTHON ?= python3
WSL_PROFILE := $(HOME)/.local/bin
export PATH := $(WSL_PROFILE):$(PATH)

TOOLS := iverilog vvp verilator yosys $(PYTHON) make cocotb-config

.PHONY: all check-tools lint test-cpu test-apb test-integrated test-python test-fault synth coverage regression clean

all: regression

check-tools:
	@for tool in $(TOOLS); do command -v $$tool >/dev/null || { echo "Missing tool: $$tool"; exit 1; }; done

lint: check-tools
	make -C 01_MIPS32_PIPELINED_CPU lint
	make -C 02_AMBA_APB_SOC lint
	make -C 04_INTEGRATED_SOC lint

test-cpu: check-tools
	make -C 01_MIPS32_PIPELINED_CPU test
	make -C 03_RTL_VERIFICATION/cocotb_cpu SIM=icarus

test-apb: check-tools
	make -C 02_AMBA_APB_SOC test
	make -C 03_RTL_VERIFICATION/cocotb_apb SIM=icarus

test-integrated: check-tools
	make -C 04_INTEGRATED_SOC test

test-python: check-tools
	mkdir -p 03_RTL_VERIFICATION/results
	cd 03_RTL_VERIFICATION && $(PYTHON) -m pytest -q tests --junitxml=results/python_model_results.xml

test-fault: check-tools
	cd 03_RTL_VERIFICATION && $(PYTHON) run_fault_injection.py

synth: check-tools
	make -C 01_MIPS32_PIPELINED_CPU synth
	make -C 02_AMBA_APB_SOC synth

coverage: check-tools test-cpu test-apb test-python
	$(PYTHON) tools/record_versions.py
	$(PYTHON) tools/generate_coverage_report.py

regression: check-tools lint test-cpu test-apb test-integrated test-python test-fault coverage synth
	$(PYTHON) tools/regression_summary.py

clean:
	make -C 01_MIPS32_PIPELINED_CPU clean
	make -C 02_AMBA_APB_SOC clean
	rm -rf 04_INTEGRATED_SOC/build
	rm -rf 03_RTL_VERIFICATION/build 03_RTL_VERIFICATION/results
