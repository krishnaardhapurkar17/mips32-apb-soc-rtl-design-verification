# Project 1 — MIPS32-Compatible Five-Stage Pipelined CPU

## 1. Objective

Design and verify a synthesizable 32-bit pipelined processor implementing a declared MIPS-compatible instruction subset. The project demonstrates RTL architecture, datapath/control design, pipeline operation, hazard handling, simulation, debugging and synthesis.

**Naming constraint:** Unless full architectural compliance is demonstrated, call this a **MIPS32-compatible instruction-subset processor**, not a fully MIPS32-compliant processor.

## 2. Scope

### Required blocks

- Program counter and instruction fetch
- Instruction decoder
- 32 × 32-bit general-purpose register file
- ALU
- Immediate generator
- Main control unit
- IF/ID, ID/EX, EX/MEM, MEM/WB pipeline registers
- Forwarding unit
- Hazard detection unit
- Data-memory interface
- Branch/jump control
- CPU top module

### Five pipeline stages

| Stage | Function |
|---|---|
| IF | Fetch instruction and calculate next sequential PC |
| ID | Decode instruction, read registers, generate controls |
| EX | ALU operation, address calculation, branch comparison |
| MEM | Data-memory access |
| WB | Write result to register file |

```text
Instruction memory -> IF -> IF/ID -> ID -> ID/EX -> EX -> EX/MEM -> MEM -> MEM/WB -> WB
                            ^             |                |                    |
                            |             +-- forwarding ---+--------------------+
                            +-- stall/flush control <--- load-use and branch decisions
```

## 3. Architectural decisions to freeze

Frozen architecture decisions:

| Decision | Selected value |
|---|---|
| ISA subset/version | 32-bit MIPS-compatible subset in Section 4 |
| Instruction width | 32 bits |
| Data width | 32 bits |
| Register count | 32 |
| Register width | 32 bits |
| Endianness | Little-endian, word accesses only |
| Reset polarity | Active-low `PRESETn` |
| Reset synchrony | Asynchronous assertion |
| Reset PC | `0x0000_0000` |
| Branch resolution stage | EX |
| Branch delay-slot policy | No delay slot; flush younger instructions on taken branch |
| Instruction memory interface | Combinational word read addressed by byte PC |
| Data memory interface | Request/ready/error handshake; request held stable until completion |
| Memory latency | Variable; the pipeline stalls while a data request is not ready |
| Alignment behavior | Aligned 32-bit `LW`/`SW` only; unaligned access raises an exception and halts |
| Signed overflow behavior | `ADD`, `SUB`, `ADDI` raise a sticky exception and halt; no exception vector/handler |

### Frozen memory map and exception policy

The integrated data interface maps APB peripherals at `0x0000_0000–0x0000_02FF` and data RAM at `0x0000_1000–0x0000_1FFF`. Other addresses return a data-interface error. Instruction fetch is a separate combinational instruction-memory port. Exceptions are reported through a sticky code and halt output; this subset has no exception vector or recovery handler.

| Exception code | Meaning |
|---|---|
| `0` | No exception |
| `1` | Signed arithmetic overflow |
| `2` | Unsupported instruction |
| `3` | Data-interface error or unaligned access |

Do not leave branch delay-slot policy ambiguous. A simplified core may choose no architectural delay slot, but must document that it is a custom subset/implementation choice and test it consistently.

## 4. Implemented instruction subset

Select only instructions fully implemented and tested.

| Instruction | Format | Required? | Test ID |
|---|---|---:|---|
| ADD | R, funct `0x20` | Yes | CPU-ALU-001 |
| SUB | R, funct `0x22` | Yes | CPU-ALU-002 |
| AND | R, funct `0x24` | Yes | CPU-ALU-003 |
| OR | R, funct `0x25` | Yes | CPU-ALU-004 |
| XOR | R, funct `0x26` | Yes | CPU-ALU-005 |
| ADDI | I, opcode `0x08` | Yes | CPU-IMM-001 |
| ANDI | I, opcode `0x0C` | Yes | CPU-IMM-002 |
| ORI | I, opcode `0x0D` | Yes | CPU-IMM-003 |
| LW | I, opcode `0x23` | Yes | CPU-MEM-001 |
| SW | I, opcode `0x2B` | Yes | CPU-MEM-002 |
| BEQ | I, opcode `0x04` | Yes | CPU-BR-001 |
| BNE | I, opcode `0x05` | Yes | CPU-BR-002 |
| NOP | `SLL $zero,$zero,0` encoding | Yes | CPU-CTRL-001 |

Unsupported instructions include byte/halfword operations and coprocessor instructions. The implemented portfolio subset is ADD, ADDU, SUB, SUBU, AND, OR, XOR, NOR, SLT, SLL, SRL, SRA, JR, ADDI, SLTI, ANDI, ORI, XORI, LW, SW, BEQ, BNE, J, and JAL.

## 5. Register-file requirements

- 32 registers, each 32 bits.
- Register zero reads as zero.
- Writes to register zero must not change its architectural value.
- Two asynchronous read ports and one clocked write port may be used for the simplified design.
- All registers reset to zero on active-low asynchronous reset.
- Test read-after-write and simultaneous read/write behavior.

## 6. Pipeline and hazard requirements

### Forwarding

At minimum, evaluate forwarding from:
- EX/MEM result to EX-stage source operands.
- MEM/WB writeback result to EX-stage source operands.

Define priority when both forwarding sources match. The newest available result must win.

### Load-use hazard

If the instruction in EX is a load and its destination is required by the instruction in ID, insert the required stall/bubble according to the chosen pipeline design.

### Control hazards

Define:
- branch decision stage,
- redirect behavior,
- which younger instructions are flushed,
- whether delay slots exist,
- interaction between stalls and flushes.

## 7. Interface contracts

Document exact ports for:
- clock/reset,
- instruction memory,
- data memory,
- optional debug/retire interface,
- optional interrupt interface.

For a tractable simulation, a combinational-read instruction/data memory model may be used if explicitly documented. Do not imply realistic SRAM timing unless modeled.

The CPU exposes a commit/debug interface with retired PC/instruction, GPR writes, and completed memory writes. The instruction-memory read is combinational; the data request/ready interface permits stalls and bridges to APB.

## 8. Verification requirements

| Test ID | Scenario | Expected result |
|---|---|---|
| CPU-RESET-001 | Assert reset | PC and control state reset as specified |
| CPU-REG-001 | Write/read register | Correct value returned |
| CPU-REG-002 | Write register zero | Register zero remains zero |
| CPU-ALU-001 | ADD | Correct arithmetic result |
| CPU-ALU-002 | SUB | Correct subtraction result |
| CPU-DEP-001 | Back-to-back RAW dependency | Correct forwarded value |
| CPU-DEP-002 | MEM/WB dependency | Correct writeback forwarding |
| CPU-HAZ-001 | Load-use dependency | Correct stall/bubble behavior |
| CPU-BR-001 | Branch taken | Correct target PC and flush |
| CPU-BR-002 | Branch not taken | Sequential flow continues |
| CPU-MEM-001 | Load word | Correct data reaches destination |
| CPU-MEM-002 | Store word | Correct address/data write |
| CPU-PROG-001 | Mixed program | Final architectural state matches reference |

## 9. Synthesis

Run Yosys using a documented script. Save:
- synthesis command/script,
- Yosys version,
- top module,
- cell statistics,
- warnings,
- unsupported constructs or black boxes.

Generic Yosys cell counts are not a technology-mapped ASIC area result. Do not report them as silicon area.

## 10. Required evidence

- Architecture diagram
- Instruction support/encoding table
- RTL source
- Lint log
- Test plan and test results
- Waveforms for forwarding, load-use stall, branch flush
- Synthesis log and statistics
- Known limitations
- Reproduction commands

## 11. Completion criteria

Project is complete for portfolio purposes only when:
- top-level elaborates,
- declared instruction tests pass,
- dependency/hazard tests pass,
- at least one mixed program passes against an independent expected result,
- overflow, unsupported-instruction and data-interface errors halt with the documented exception code,
- synthesis completes,
- evidence is recorded,
- limitations are disclosed.

## 12. Implementation status

| Deliverable | Status | Evidence |
|---|---|---|
| Architecture and ISA subset | Complete | Decisions and opcode table above |
| Five-stage RTL | Complete | `01_MIPS32_PIPELINED_CPU/rtl/` |
| Directed pipeline and exception tests | Complete | `01_MIPS32_PIPELINED_CPU/build/cpu_sim.log` |
| Lint and generic synthesis | Complete | `build/verilator_lint.log`, `build/yosys_synth.log` |
| Shared Python scoreboard with variable data waits | Complete | `03_RTL_VERIFICATION/results/cpu_results.xml`; `03_RTL_VERIFICATION/results/cpu_coverage.json` |
| CPU/APB integration demonstration | Complete | `04_INTEGRATED_SOC/build/integrated_soc.log`; `04_INTEGRATED_SOC/build/integrated_soc.vcd` |

Known limitations include the bounded instruction subset, no exception vector/handler, no cache or MMU, no byte/halfword operations, combinational instruction fetch, and generic (not technology-mapped) synthesis. Data-memory stalls refresh ID/EX source operands when a matching writeback completes so dependent instructions use the committed value.
