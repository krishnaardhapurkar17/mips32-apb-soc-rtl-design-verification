VERIF_ROOT := ../03_RTL_VERIFICATION
CPU_RTL := ../01_MIPS32_PIPELINED_CPU/rtl
APB_RTL := ../02_AMBA_APB_SOC/rtl
BUILD_DIR := build
SIM := $(BUILD_DIR)/integrated_soc.vvp
VERILATOR ?= verilator
SOURCES := \
  $(CPU_RTL)/mips32_alu.sv \
  $(CPU_RTL)/mips32_decoder.sv \
  $(CPU_RTL)/mips32_regfile.sv \
  $(CPU_RTL)/mips32_cpu.sv \
  $(APB_RTL)/apb_gpio.sv \
  $(APB_RTL)/apb_timer.sv \
  $(APB_RTL)/apb_uart_tx.sv \
  $(APB_RTL)/apb_soc.sv \
  rtl/cpu_apb_bridge.sv \
  rtl/integrated_soc.sv \
  tb/tb_integrated_soc.sv
RTL_SOURCES := $(filter-out tb/tb_integrated_soc.sv,$(SOURCES))

SHELL := /bin/bash
.SHELLFLAGS := -o pipefail -c

.PHONY: test lint

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

test: $(SIM)
	mkdir -p $(BUILD_DIR)
	vvp $(SIM) | tee $(BUILD_DIR)/integrated_soc.log

lint: | $(BUILD_DIR)
	$(VERILATOR) --lint-only --Wall --top-module integrated_soc $(RTL_SOURCES) 2>&1 | tee $(BUILD_DIR)/verilator_lint.log

$(SIM): $(SOURCES) program.hex
	mkdir -p $(BUILD_DIR)
	iverilog -g2012 -s tb_integrated_soc -o $(SIM) $(SOURCES)
