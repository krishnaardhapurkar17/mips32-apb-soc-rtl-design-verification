# Three-Day Execution Plan

## Operating principles

1. Freeze interfaces and scope before implementation.
2. Build small modules and test each module immediately.
3. Integrate incrementally; do not defer all integration to the final hours.
4. Run lint before simulation and synthesis.
5. Keep a known-good Git commit at the end of each work block.
6. Prioritize correctness and evidence over feature count.
7. Do not mark a task complete without a reproducible command and output.

## Day 1 — MIPS32 pipelined CPU

### Goal

Produce a synthesizable five-stage pipelined CPU implementing a clearly declared MIPS-compatible subset, with evidence for instruction execution, forwarding, stalls, flushes, and synthesis.

### Suggested schedule

| Block | Target work | Exit condition |
|---|---|---|
| 0 | Freeze ISA subset and interface | Instruction table and architecture spec exist |
| 1 | ALU, register file, immediate generator | Unit tests pass |
| 2 | Decode/control and single-cycle datapath | Basic program executes |
| 3 | Pipeline registers and stage integration | Pipeline advances correctly |
| 4 | Forwarding and hazard detection | Dependency tests pass |
| 5 | Branch/jump, memory, reset | Control-flow tests pass |
| 6 | Lint, regression, synthesis | Reports and waveforms saved |

### Recommended instruction subset

Choose a manageable subset and document exact encodings and semantics. A possible subset:

- R-type: ADD, SUB, AND, OR, XOR, NOR, SLT
- Shifts: SLL, SRL, SRA (optional if time allows)
- Immediate: ADDI, ANDI, ORI, SLTI
- Memory: LW, SW
- Branch: BEQ, BNE
- Jump: J, JAL, JR (only if fully implemented and tested)

Do not describe the core as fully MIPS32-compliant unless the complete relevant ISA specification and architectural requirements have been implemented and verified.

### Day 1 exit gate

- [x] Top-level elaborates
- [x] No unexplained lint errors
- [x] Directed tests pass
- [x] Hazard tests pass
- [x] Program-level test passes
- [x] Synthesis completes
- [x] Evidence is recorded

## Day 2 — APB subsystem

### Goal

Build an APB-based peripheral subsystem with a defined register map and tests for protocol behavior and peripheral functions.

### Suggested schedule

| Block | Target work | Exit condition |
|---|---|---|
| 0 | Freeze APB signals and address map | Interface and register spec exist |
| 1 | APB master/BFM and slave register template | Basic transfer passes |
| 2 | Address decoder and routing | Correct slave selected |
| 3 | GPIO | Read/write tests pass |
| 4 | UART TX | Frame timing/bit sequence test passes |
| 5 | Timer and interrupt output | Expiry/clear tests pass |
| 6 | Lint, regression, synthesis | Reports and waveforms saved |

### Protocol checks

For a basic APB transfer:
- Setup phase: `PSEL=1`, `PENABLE=0`.
- Access phase: `PSEL=1`, `PENABLE=1`.
- Transfer completes when `PREADY=1`.
- `PADDR`, `PWRITE`, `PSEL`, and write data remain stable through wait states, as applicable.
- Read data is sampled on a completed read transfer.
- Define behavior for unmapped addresses and `PSLVERR`.

State explicitly whether the design implements APB3/APB4 features. Do not imply full AMBA compliance if optional features are absent.

### Day 2 exit gate

- [x] APB transactions pass
- [x] Address decoding passes
- [x] GPIO tests pass
- [x] UART TX test passes
- [x] Timer tests pass
- [x] Interrupt behavior passes
- [x] Synthesis completes
- [x] Evidence is recorded

## Day 3 — Verification and integration

### Goal

Create a repeatable verification environment with independent expected-result checking, assertions, random tests, coverage and a regression summary. Integrate only what can be validated.

### Suggested schedule

| Block | Target work | Exit condition |
|---|---|---|
| 0 | Verification plan/test matrix | Requirements trace to tests |
| 1 | SV testbench and directed tests | Directed regression passes |
| 2 | Python reference model | Independent expected results available |
| 3 | Cocotb driver/monitor/scoreboard | Mismatches detected |
| 4 | Random stimulus and seed control | Repeatable randomized run |
| 5 | Assertions and coverage | Properties/coverage report generated |
| 6 | Regression, integration, docs | Final evidence package complete |

### Day 3 exit gate

- [x] Directed and random regressions run
- [x] Scoreboard compares actual versus expected behavior
- [x] At least one intentionally injected fault is detected
- [x] Assertions are exercised (Python/Cocotb and testbench checks)
- [x] Coverage counters are defined; no percentage is reported without a denominator
- [x] Test seeds are recorded
- [x] Final limitations are explicit
- [x] Integrated demo passes or is clearly marked incomplete

## Scope-control rule

If schedule slips, reduce optional features in this order:
1. Optional CPU instructions.
2. Optional UART receive path.
3. Advanced cache or performance features.
4. Physical-design flow.

Do not remove:
- basic directed tests,
- independent scoreboard checking,
- reset testing,
- hazard/protocol tests,
- reproducible regression,
- evidence capture.

## Execution status

The CPU, APB subsystem, Cocotb/Python verification environment, and integrated
CPU-to-APB demonstration are implemented and their documented regressions pass.
The project tracker and evidence register contain current results. The release
commit/tag and optional environment checks are still pending; see
`00_MASTER_TRACKER.md`.
