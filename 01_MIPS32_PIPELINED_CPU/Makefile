IVERILOG ?= iverilog
VVP ?= vvp
VERILATOR ?= verilator
YOSYS ?= yosys

SHELL := /bin/bash
.SHELLFLAGS := -o pipefail -c

RTL := $(filter-out rtl/mips32_assertions.sv,$(wildcard rtl/*.sv))
ASSERTION_RTL := rtl/mips32_assertions.sv
TEST_RTL := $(RTL) $(ASSERTION_RTL)
TB := tb/tb_mips32_cpu.sv
BUILD_DIR := build

.PHONY: all test lint synth clean

all: test

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(BUILD_DIR)/tb_mips32_cpu.vvp: $(RTL) $(TB) | $(BUILD_DIR)
	$(IVERILOG) -g2012 -Wall -s tb_mips32_cpu -o $@ $(TEST_RTL) $(TB)

test: $(BUILD_DIR)/tb_mips32_cpu.vvp
	$(VVP) $< | tee $(BUILD_DIR)/cpu_sim.log

lint: | $(BUILD_DIR)
	$(VERILATOR) --lint-only --Wall --top-module mips32_cpu $(TEST_RTL) 2>&1 | tee $(BUILD_DIR)/verilator_lint.log

synth: | $(BUILD_DIR)
	$(YOSYS) -p "read_verilog -sv $(RTL); hierarchy -top mips32_cpu; proc; opt; check; stat" | tee $(BUILD_DIR)/yosys_synth.log

clean:
	rm -rf $(BUILD_DIR)
