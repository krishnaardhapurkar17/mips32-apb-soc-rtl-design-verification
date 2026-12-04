# Project 3 — RTL Verification Environment

This project verifies the MIPS-compatible CPU and APB subsystem with an
independent Python architectural model, Cocotb drivers/scoreboards, seeded
stimulus, Python protocol checks, and machine-readable results.

## Requirements and setup

Run from Ubuntu 26.04 under WSL, in this directory:

```bash
make install
```

The virtual environment is created at `~/rtl_portfolio_venv` to keep Cocotb's
simulator makefiles outside the workspace path (which contains spaces). It
installs the versions declared in `requirements.txt`.
The RTL simulators (`iverilog` and GNU Make) must already be on the WSL `PATH`.

## Regression commands

```bash
make unit
make cpu
make apb
make regression
```

- `unit` tests the independent CPU model and instruction generators.
- `cpu` runs a directed architectural scoreboard and three reproducible
  arithmetic-program seeds. Data requests receive deterministic/seeded wait
  states; commit PC, instruction, register writes, stores, and the final memory
  image are compared with the reference model.
- `apb` runs GPIO, UART, timer, error-response, and APB wait-state checks against
  the APB register model. The bus driver asserts control stability through
  access wait states and checks a configured UART serial frame.
- `integrated` runs the end-to-end CPU/RAM/APB demo.
- `fault-injection` corrupts one ALU result bit, requires the scoreboard to
  detect it, then reruns the unmodified directed CPU regression.
- `regression` runs every group above and propagates failures as a nonzero exit
  status.

## Outputs

Cocotb writes xUnit XML results and JSON coverage summaries under `results/`;
simulator build products are under `build/`. The CPU JSON records each seed,
retired instruction count, memory transaction/wait counts, and architectural
coverage counters. The APB JSON records its fixed seed, exercised slave/error
classes, register access count, and wait-state profile.

The protocol stability checks are executable Python assertions in the Cocotb
drivers, not a formal proof or a standalone SystemVerilog Assertions suite.
Coverage is scenario/counter evidence only; it is not a correctness proof.
The APB Python model focuses on register-visible behavior exercised here;
UART framing and peripheral behavior are also checked by the standalone APB
subsystem regression.
