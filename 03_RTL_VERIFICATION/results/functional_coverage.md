# Functional Coverage Report

Native SystemVerilog covergroups are not claimed: Icarus Verilog does not support
SystemVerilog covergroup sampling in this environment.

## Cocotb/Python coverage
- APB errors_exercised: `['unmapped', 'unaligned', 'UART busy']`
- APB gpio_register_accesses: `48`
- APB seed: `659918`
- APB slaves_exercised: `['GPIO', 'UART', 'timer']`
- APB wait_state_cycles_per_transfer: `2`
- CPU coverage directed: `{'ADD': 3, 'ADDI': 5, 'AND': 1, 'ANDI': 1, 'BEQ_NOT_TAKEN': 1, 'BEQ_TAKEN': 1, 'BNE_TAKEN': 1, 'LW': 1, 'OR': 1, 'ORI': 1, 'SUB': 1, 'SW': 1, 'XOR': 1, 'branch_flushes': 2, 'data_transactions': 2, 'data_wait_cycles': 4, 'load_use_stalls': 1, 'retired': 19, 'seed': 12648430}`
