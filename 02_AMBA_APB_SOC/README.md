# APB Peripheral Subsystem

This project implements a 32-bit, single-master APB3-style subsystem with GPIO, UART TX, a timer and a timer interrupt output. It does not claim full AMBA APB compliance. The frozen protocol profile and register semantics are in [the project specification](../Docs/04_PROJECT_2_APB_SOC_SPEC.md).

## Structure

- `rtl/apb_soc.sv`: address decoder, selected-slave routing and top-level APB response.
- `rtl/apb_gpio.sv`: 32-bit DATA/DIR registers and synchronized INPUT.
- `rtl/apb_uart_tx.sv`: configurable-divisor, 8-N-1 UART transmitter.
- `rtl/apb_timer.sv`: one-shot/periodic counter and W1C expiry interrupt.
- `tb/tb_apb_soc.sv`: directed SystemVerilog transaction BFM and peripheral checks.

APB transfers use SETUP (`PSEL=1`, `PENABLE=0`) followed by ACCESS (`PSEL=1`, `PENABLE=1`). The testbench instantiates `APB_WAIT_CYCLES=2`, checks that controls remain stable while `PREADY=0`, and exercises consecutive transfers without dropping `PSEL`. The synthesizable top defaults to zero interconnect wait cycles.

## Build and verification

From this directory in Ubuntu/WSL:

```bash
make test
make lint
make synth
```

`make test` runs the Icarus Verilog directed regression and writes `build/apb_sim.log` plus separate zero-wait and two-wait-cycle VCDs. `make lint` runs Verilator with `--Wall`; any warnings must be reviewed. `make synth` runs generic Yosys synthesis and writes `build/yosys_synth.log`. Build products are generated under `build/`.

The directed regression checks reset values, setup/access sequencing, write/read behavior, back-to-back transfers, wait-state stability, unmapped and unaligned error responses, GPIO synchronization, UART frame bits and busy handling, one-shot and periodic timer expiry/clear, and IRQ behavior. It is not a randomized regression, formal proof, or full protocol compliance suite.

The shared Cocotb APB reference-model test is included in
[`03_RTL_VERIFICATION`](../03_RTL_VERIFICATION/README.md). The optional CPU/APB
bridge and end-to-end program are in
[`04_INTEGRATED_SOC`](../04_INTEGRATED_SOC/README.md), outside this standalone
subsystem's RTL.
