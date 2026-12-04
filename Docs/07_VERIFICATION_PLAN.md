# Verification Plan

## 1. Purpose

Define how the CPU and APB subsystem will be verified, how expected results are computed, and what evidence is required before declaring success.

## 2. Implemented verification architecture

Proposed flow:

```text
Test / Sequence
      |
      v
Stimulus Driver  -----> DUT
      |                  |
      v                  v
Transaction Log       Monitor
                         |
                         v
                    Scoreboard <----- Reference Model
                         |
                         v
                   Pass / Fail
                         |
            +------------+------------+
            |            |            |
         Assertions   Coverage    Regression
```

The RTL-facing directed testbenches use SystemVerilog; Cocotb/Python provides
the independent models, transaction drivers, scoreboards, seeded stimulus and
regression automation. Assertions are Python/Cocotb and testbench checks; no
standalone SystemVerilog Assertions suite is claimed.

This is not a UVM environment unless a genuine UVM implementation is added and run with a compatible simulator.

## 3. Verification levels

### Unit-level
- ALU operations
- Register-file read/write
- Immediate generation
- Decoder/control outputs
- Forwarding selection
- Hazard detection
- APB register block
- GPIO/UART/timer

### Subsystem-level
- CPU pipeline programs
- APB master/slave transactions
- Address decode and peripheral selection

### Integration-level
- CPU instruction execution through memory
- CPU data access
- CPU memory-mapped peripheral access, if bridge/integration is implemented
- End-to-end program behavior

## 4. Test categories

- Directed tests: deterministic, hand-crafted corner cases.
- Randomized tests: random operands/transactions with recorded seeds.
- Negative tests: invalid addresses, illegal or unsupported instructions, invalid protocol sequences where the design defines behavior.
- Reset tests: reset at startup and, where supported, during activity.
- Regression: repeatable execution of the complete selected test set.

## 5. Scoreboard requirements

A scoreboard must:
- derive expected behavior independently from the DUT output,
- compare at architecturally meaningful points,
- report the first mismatch with test/seed/cycle/address/instruction context,
- distinguish expected exceptions/unsupported behavior from failures,
- produce machine-readable and human-readable summaries.

Do not duplicate the DUT's internal implementation line-for-line in the reference model. Use an independent architectural model.

## 6. CPU reference model

Maintain architectural state:
- PC
- 32 architectural registers
- memory model
- instruction semantics for the supported subset

At retirement/commit or another well-defined observation point, compare:
- PC/next PC
- register writes
- memory writes
- branch outcome
- exception/unsupported instruction behavior, if implemented

If no retire interface exists, add a debug/commit interface or compare final architectural state after program completion. Document the chosen method.

## 7. APB reference model

Maintain a software model of:
- address map,
- peripheral register values,
- read/write side effects,
- timer progression,
- UART transmit behavior,
- interrupt status.

Compare completed transactions and externally visible peripheral outputs.

## 8. Implemented protocol and scoreboard checks

The CPU scoreboard compares every committed instruction and side effect to the
independent model and checks that a pending data request remains stable while
`dmem_ready` is low. The APB driver checks setup/access sequencing, stable
address/control/data during wait states, bounded completion, expected
`PSLVERR`, and model/DUT read-data equality. Directed and integration
testbenches also check reset, branch flow, memory results and peripheral
outputs. These checks are executable test assertions, not a formal proof.

## 9. Functional coverage

Define bins and denominators before reporting percentages.

CPU coverage candidates:
- each implemented opcode,
- each ALU operation,
- register-zero source/destination cases,
- EX/MEM forwarding,
- MEM/WB forwarding,
- load-use stall,
- branch taken/not taken,
- memory read/write,
- reset.

APB coverage candidates:
- each slave selected,
- read/write,
- each register accessed,
- back-to-back transactions,
- wait-state lengths,
- unmapped address,
- error response,
- timer expiry,
- UART busy/idle behavior.

Coverage counters are not proof of correctness. They show which planned scenarios were exercised.

## 10. Fault injection

Demonstrate that the verification environment can detect a deliberately introduced fault, for example:
- invert one ALU result bit,
- corrupt a register-file write,
- alter an APB read-data mux,
- suppress a timer interrupt.

Run the test, preserve the failing log, revert the injected fault, and prove the normal regression passes again. Clearly label fault-injection runs; never leave the fault in the final design.

## 11. Regression policy

Every regression run must record:
- source commit,
- simulator and version,
- command,
- test list,
- random seed(s),
- pass/fail/skip counts,
- runtime,
- output log paths.

A failure must return a nonzero process exit code so automated workflows can detect it.

## 12. Completion criteria

- Verification plan maps requirements to tests.
- Directed tests cover required functions.
- Scoreboard compares against independent expected behavior.
- Random tests are reproducible.
- Assertions are enabled and exercised.
- Coverage definitions and results are saved.
- At least one fault-injection experiment proves checker sensitivity.
- Known verification gaps are documented.

## 13. Implemented environment and measured results

The shared environment is implemented in `03_RTL_VERIFICATION/` and run with
`make regression`. It consists of:

- pytest unit tests for the independent CPU model and instruction generators.
- Cocotb CPU driver/scoreboard comparing every committed PC, instruction,
  register side effect and store against the architectural model. The driver
  also checks stable CPU data requests during wait states.
- Cocotb APB driver/model checking GPIO register traffic, timer expiry/status,
  UART configuration and framing, invalid accesses, UART busy rejection, and
  stable APB controls during the configured two wait cycles.
- An Icarus SystemVerilog integration test that checks the CPU-to-RAM and
  CPU-to-APB paths, GPIO readback, timer status/IRQ, and UART serial output.
- An ALU bit-flip fault injection that must fail the scoreboard, followed by a
  passing run of the unmodified CPU.

The checks are Python/Cocotb assertions and SystemVerilog testbench checks;
native procedural SystemVerilog assertions are instantiated in standalone CPU/APB testbenches.
There is no formal property suite or SystemVerilog covergroup implementation in Icarus.
Coverage JSON
contains scenario counters, not a percentage or proof of correctness.

Reproducible CPU program seeds are `0x1234`, `0x5EED`, and `0xC0FFEE`; the
directed CPU test uses `0xC0FFEE`. The APB GPIO sequence uses seed `0xA11CE`.
Results are written to `03_RTL_VERIFICATION/results/` and simulator logs,
waveforms and fault-injection outputs are stored under the projects' `build/`
directories. See `05_EVIDENCE_AND_OUTPUT_REGISTER.md` for exact pass counts.

## 14. Current implementation status

| Deliverable | Status | Evidence |
|---|---|---|
| Independent CPU model and unit tests | Complete | Four pytest cases pass |
| CPU Cocotb driver and architectural scoreboard | Complete | Two Cocotb tests pass; three seeded 32-instruction programs |
| APB Cocotb driver and register model | Complete | One Cocotb test passes; GPIO, UART, timer and errors exercised |
| Protocol and scoreboard assertions | Complete | Request/control stability and expected/actual comparisons in Cocotb |
| Machine-readable results and coverage counters | Complete | xUnit XML plus CPU/APB JSON under `03_RTL_VERIFICATION/results/` |
| Fault-injection sensitivity and recovery | Complete | Injected ALU corruption detected; normal directed test passes afterward |
| Formal/SVA suite | Not implemented | Deliberately not claimed |
| Verification limitations | Documented | This section and project README |
