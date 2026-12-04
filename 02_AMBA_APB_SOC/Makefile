IVERILOG ?= iverilog
VVP ?= vvp
VERILATOR ?= verilator
YOSYS ?= yosys

SHELL := /bin/bash
.SHELLFLAGS := -o pipefail -c

RTL := $(filter-out rtl/apb_assertions.sv,$(wildcard rtl/*.sv))
ASSERTION_RTL := rtl/apb_assertions.sv
TEST_RTL := $(RTL) $(ASSERTION_RTL)
TB := tb/tb_apb_soc.sv
BUILD_DIR := build

.PHONY: all test lint synth clean

all: test

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(BUILD_DIR)/tb_apb_soc_wait2.vvp: $(RTL) $(TB) | $(BUILD_DIR)
	$(IVERILOG) -g2012 -Wall -s tb_apb_soc -Ptb_apb_soc.WAIT_CYCLES=2 -o $@ $(TEST_RTL) $(TB)

$(BUILD_DIR)/tb_apb_soc_wait0.vvp: $(RTL) $(TB) | $(BUILD_DIR)
	$(IVERILOG) -g2012 -Wall -s tb_apb_soc -Ptb_apb_soc.WAIT_CYCLES=0 -o $@ $(TEST_RTL) $(TB)

test: $(BUILD_DIR)/tb_apb_soc_wait2.vvp $(BUILD_DIR)/tb_apb_soc_wait0.vvp
	$(VVP) $(BUILD_DIR)/tb_apb_soc_wait2.vvp | tee $(BUILD_DIR)/apb_sim.log
	$(VVP) $(BUILD_DIR)/tb_apb_soc_wait0.vvp | tee -a $(BUILD_DIR)/apb_sim.log

lint: | $(BUILD_DIR)
	$(VERILATOR) --lint-only --Wall --top-module apb_soc $(TEST_RTL) 2>&1 | tee $(BUILD_DIR)/verilator_lint.log

synth: | $(BUILD_DIR)
	$(YOSYS) -p "read_verilog -sv $(RTL); hierarchy -top apb_soc; proc; opt; check; stat" | tee $(BUILD_DIR)/yosys_synth.log

clean:
	rm -rf $(BUILD_DIR)
