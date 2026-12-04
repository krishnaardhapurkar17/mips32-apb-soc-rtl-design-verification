SIM ?= icarus
TOPLEVEL_LANG := verilog
TOPLEVEL := mips32_cpu
COCOTB_TEST_MODULES := test_cpu_cocotb
PROJECT_ROOT := ../..
VERIF_ROOT := ..
CPU_RTL_DIR ?= $(PROJECT_ROOT)/01_MIPS32_PIPELINED_CPU/rtl
SIM_BUILD ?= $(VERIF_ROOT)/build/cocotb_cpu
COCOTB_RESULTS_FILE ?= $(VERIF_ROOT)/results/cpu_results.xml
VERILOG_SOURCES := \
  $(CPU_RTL_DIR)/mips32_alu.sv \
  $(CPU_RTL_DIR)/mips32_assertions.sv \
  $(CPU_RTL_DIR)/mips32_decoder.sv \
  $(CPU_RTL_DIR)/mips32_regfile.sv \
  $(CPU_RTL_DIR)/mips32_cpu.sv
COMPILE_ARGS += -g2012
PYTHON_BIN ?= $(HOME)/rtl_portfolio_venv/bin/python3
export PATH := $(HOME)/rtl_portfolio_venv/bin:$(PATH)
export PYTHONPATH := $(VERIF_ROOT):$(PYTHONPATH)
empty :=
space := $(empty) $(empty)
COCOTB_MAKEFILES := $(shell cocotb-config --makefiles)

include $(subst $(space),\$(space),$(COCOTB_MAKEFILES))/Makefile.sim
