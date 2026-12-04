SIM ?= icarus
TOPLEVEL_LANG := verilog
TOPLEVEL := apb_soc
COCOTB_TEST_MODULES := test_apb_cocotb
PROJECT_ROOT := ../..
VERIF_ROOT := ..
APB_RTL_DIR := $(PROJECT_ROOT)/02_AMBA_APB_SOC/rtl
SIM_BUILD ?= $(VERIF_ROOT)/build/cocotb_apb
COCOTB_RESULTS_FILE ?= $(VERIF_ROOT)/results/apb_results.xml
VERILOG_SOURCES := \
  $(APB_RTL_DIR)/apb_assertions.sv \
  $(APB_RTL_DIR)/apb_gpio.sv \
  $(APB_RTL_DIR)/apb_timer.sv \
  $(APB_RTL_DIR)/apb_uart_tx.sv \
  $(APB_RTL_DIR)/apb_soc.sv
COMPILE_ARGS += -g2012 -Papb_soc.APB_WAIT_CYCLES=2
PYTHON_BIN ?= $(HOME)/rtl_portfolio_venv/bin/python3
export PATH := $(HOME)/rtl_portfolio_venv/bin:$(PATH)
export PYTHONPATH := $(VERIF_ROOT):$(PYTHONPATH)
empty :=
space := $(empty) $(empty)
COCOTB_MAKEFILES := $(shell cocotb-config --makefiles)

include $(subst $(space),\$(space),$(COCOTB_MAKEFILES))/Makefile.sim
