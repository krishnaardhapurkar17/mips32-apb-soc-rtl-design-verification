# RTL Design and Verification Portfolio

This workspace contains three related RTL projects and a runnable integrated
demo:

1. [Five-stage MIPS-compatible CPU](01_MIPS32_PIPELINED_CPU/README.md)
2. [APB peripheral subsystem](02_AMBA_APB_SOC/README.md)
3. [Python/Cocotb verification environment](03_RTL_VERIFICATION/README.md)
4. [Integrated CPU, memory, APB bridge, GPIO, UART and timer](04_INTEGRATED_SOC/README.md)

The CPU implements a documented instruction subset; it is not a fully MIPS32
compliant processor. The APB block implements a documented APB3-style profile,
not the complete AMBA specification. The integration demo does not implement
interrupt handling in the CPU.

## Run the complete regression

Use Ubuntu 26.04 under WSL and GNU Make, Icarus Verilog, Python 3, and the
packages in `03_RTL_VERIFICATION/requirements.txt`:

```bash
cd "/mnt/d/rtl project/03_RTL_VERIFICATION"
make install
make regression
```

The Python environment is created at `~/rtl_portfolio_venv`; this avoids a
Cocotb makefile path issue caused by the workspace's spaces. The regression
runs pytest, CPU and APB Cocotb tests, an end-to-end SystemVerilog integration
test, and a negative fault-injection/recovery check.

For standalone project validation:

```bash
cd "/mnt/d/rtl project/01_MIPS32_PIPELINED_CPU" && make test lint synth
cd "/mnt/d/rtl project/02_AMBA_APB_SOC" && make test lint synth
```

## Documentation and evidence

Project specifications, execution tracking, known issues, acceptance criteria,
and evidence are maintained in [Docs/](Docs/README.md). Simulation reports,
coverage JSON, logs and waveforms are stored under the corresponding project
`build/` or `results/` directories.

Generic Yosys cell counts are not technology-mapped area. No formal proof,
static timing closure, full ISA compliance, or full AMBA compliance is claimed.
