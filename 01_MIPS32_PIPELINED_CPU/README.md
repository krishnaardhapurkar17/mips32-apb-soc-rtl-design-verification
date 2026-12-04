# Five-Stage MIPS-Compatible CPU

This project is a 32-bit five-stage IF/ID/EX/MEM/WB processor implementing the bounded instruction subset and exception policy in [the CPU specification](../Docs/03_PROJECT_1_MIPS32_CPU_SPEC.md). It is not a full MIPS32 implementation.

## RTL

- `rtl/mips32_cpu.sv`: pipeline, forwarding, load-use interlock, branch flush, data handshake and commit interface.
- `rtl/mips32_decoder.sv`: supported opcode/function decoding.
- `rtl/mips32_alu.sv`: arithmetic, logic and signed overflow detection.
- `rtl/mips32_regfile.sv`: 32 × 32-bit register file with hardwired `$zero`.
- `tb/tb_mips32_cpu.sv`: self-checking instruction-memory/data-memory testbench.

The instruction port is combinational. The data port is a request/ready/error handshake and remains stable through wait states. Signed overflow, unsupported instructions, and data-interface errors halt the CPU with a sticky exception code; no exception vector or handler is implemented. A commit/debug port exposes retired instruction and side-effect information.

Supported instructions: `ADD`, `ADDU`, `SUB`, `SUBU`, `AND`, `OR`, `XOR`, `NOR`,
`SLT`, `SLL`, `SRL`, `SRA`, `JR`, `ADDI`, `SLTI`, `ANDI`, `ORI`, `XORI`,
`LW`, `SW`, `BEQ`, `BNE`, `J`, and `JAL`.

## Build and verification

From this directory in Ubuntu/WSL:

```bash
make test
make lint
make synth
```

The directed test exercises the supported arithmetic/logic operations, forwarding, a load-use stall, branches and flushes, a memory round-trip, `$zero`, overflow suppression, illegal-instruction halt, and unaligned-access halt. Logs and the VCD are saved under `build/`.

The shared Cocotb architectural scoreboard, including variable data-memory
wait states and reproducible arithmetic programs, is in
[`03_RTL_VERIFICATION`](../03_RTL_VERIFICATION/README.md). It also covers
writeback-to-ID/EX operand retention while a preceding memory request stalls.
