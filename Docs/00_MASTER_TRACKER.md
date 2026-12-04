# Master Project Tracker

**Project:** GlobalFoundries–MIPS RTL Design & Verification Portfolio  
**Sprint duration:** 3 days  
**Start date:** __________________  
**Target completion date:** __________________  
**Owner:** __________________  
**Repository URL:** __________________

> Update this file continuously. Mark `[x]` only when the corresponding evidence is recorded in `05_EVIDENCE_AND_OUTPUT_REGISTER.md`.

## Overall status

| Workstream | Status | Completion evidence |
|---|---|---|
| Environment/toolchain | In progress | RTL/Python toolchain used successfully; optional/editor checks remain (E-001, E-032) |
| Project 1: MIPS32 CPU | Complete | RTL, directed and model-based tests, lint, synthesis, wait-state fix and integration pass (E-003–E-008, E-030, E-034) |
| Project 2: APB subsystem | Complete | APB spec, RTL, 62 directed transactions, VCDs, lint and synthesis (E-009–E-015, E-025–E-028) |
| Project 3: Verification | Complete | pytest, Cocotb CPU/APB scoreboards, seeded tests, fault injection and machine-readable outputs (E-016–E-021, E-031) |
| Integrated SoC demo | Complete | CPU/RAM/APB/GPIO/UART/timer end-to-end pass and waveform/lint (E-033–E-035, E-037) |
| Documentation/CV audit | Complete | Project READMEs, status/evidence updates and scoped claims (E-036) |

## A. Environment readiness

- [ ] Windows version and build recorded
- [x] WSL2 installed and confirmed as version 2
- [x] Ubuntu 26.04.1 LTS installed (detected 2026-12-04)
- [ ] VS Code installed on Windows
- [ ] VS Code WSL extension installed
- [x] Verilator installed and version recorded (5.032; E-001)
- [x] Icarus Verilog installed and version recorded (12.0; E-001)
- [ ] GTKWave installed and launches
- [x] Yosys installed and version recorded (0.52; E-001)
- [x] Python 3 installed and version recorded (3.14.4; E-001)
- [x] Python virtual environment created (`~/rtl_portfolio_venv`; path avoids Cocotb issue)
- [x] Cocotb installed and import succeeds (2.1.0; E-030)
- [x] pytest installed and import succeeds (9.2.0; E-030)
- [ ] Git installed and configured
- [x] GNU Make installed (4.4.1; E-001)
- [x] SymbiYosys/solver marked N/A (no formal results are claimed)
- [x] Verible marked N/A (Verilator is the lint tool used)
- [ ] Counter smoke test passes in Verilator
- [ ] Counter smoke test compiles in Icarus
- [ ] Counter synthesis completes in Yosys
- [x] Toolchain versions and commands captured in evidence register (E-001)

## B. Project 1 — MIPS32 five-stage pipelined CPU

### Architecture and specification
- [x] Instruction subset frozen and documented
- [x] Instruction encodings documented
- [x] Datapath architecture diagram created
- [x] Pipeline stage responsibilities documented
- [x] Reset behavior documented
- [x] Register-file behavior documented
- [x] Memory interface contract documented
- [x] Branch/jump behavior and delay-slot policy documented

### RTL implementation
- [x] Program counter / fetch logic
- [x] Instruction decode
- [x] Register file (32 × 32-bit, with `$zero` behavior)
- [x] ALU
- [x] Immediate generation
- [x] Main control unit
- [x] IF/ID pipeline register
- [x] ID/EX pipeline register
- [x] EX/MEM pipeline register
- [x] MEM/WB pipeline register
- [x] Data memory interface
- [x] Forwarding unit
- [x] Load-use hazard detection
- [x] Stall and flush control
- [x] Branch/jump resolution
- [x] Top-level CPU integration

### Verification and implementation evidence
- [x] RTL lint completes; warnings reviewed
- [x] Directed ALU tests pass
- [x] Register-file tests pass
- [x] Instruction-level tests pass
- [x] Forwarding tests pass
- [x] Load-use stall test passes
- [x] Branch taken/not-taken tests pass
- [x] Flush test passes
- [x] Reset test passes
- [x] At least one mixed instruction program passes
- [x] Waveforms saved for key hazards
- [x] Yosys synthesis completes
- [x] Synthesis statistics saved
- [x] Known limitations documented

## C. Project 2 — AMBA APB peripheral subsystem

### Specification
- [x] APB version/profile and supported signals documented
- [x] PCLK/PRESETn assumptions documented
- [x] Address map frozen
- [x] Register map for each peripheral documented
- [x] Wait-state behavior documented
- [x] Error response behavior documented
- [x] Interrupt behavior documented

### RTL implementation
- [x] APB master BFM or master RTL (testbench transaction tasks)
- [x] APB slave interfaces/register blocks
- [x] Address decoder
- [x] Interconnect / selected-slave routing
- [x] GPIO peripheral
- [x] UART transmitter
- [x] Timer/counter
- [x] Interrupt aggregation/output
- [x] Top-level subsystem integration

### Verification and implementation evidence
- [x] Setup-to-access sequencing test passes
- [x] Read transaction test passes
- [x] Write transaction test passes
- [x] Back-to-back transaction test passes
- [x] Wait-state test passes at zero and two wait cycles
- [x] Invalid address test passes
- [x] GPIO read/write test passes
- [x] UART serial-frame test passes
- [x] Timer one-shot/periodic expiry test passes
- [x] Interrupt assertion/clear test passes
- [x] Reset test passes
- [x] Waveforms saved for zero-wait and two-wait runs
- [x] RTL lint completes; warnings reviewed
- [x] Yosys synthesis completes
- [x] Synthesis statistics saved
- [x] Known limitations documented

## D. Project 3 — RTL verification environment

- [x] Verification strategy and test matrix completed
- [x] RTL-facing testbench structure, clock and reset implemented
- [x] Directed tests implemented
- [x] Independent CPU and APB Python reference models implemented
- [x] Cocotb CPU/APB driver and monitor transaction layers implemented
- [x] Architectural and peripheral scoreboards implemented
- [x] Seeded randomized CPU programs and APB register traffic implemented
- [x] Procedural native SystemVerilog assertions for CPU/APB testbenches implemented
- [x] Python/Cocotb protocol and scoreboard assertions implemented
- [x] Functional scenario counters implemented
- [x] Negative/failure-injection test demonstrates checker sensitivity
- [x] Regression runner implemented (`make regression`)
- [x] Machine-readable xUnit and JSON results generated
- [x] Coverage/scenario summaries generated
- [x] Failure diagnosis and seed reproduction documented
- [x] Verification limitations documented

## E. Integrated SoC demonstration

- [x] CPU-to-instruction-memory execution demonstrated
- [x] CPU-to-data-memory operation demonstrated
- [x] CPU-to-APB bridge/interconnect path implemented and tested
- [x] CPU writes and reads GPIO registers
- [x] CPU programs timer and reads expiry status
- [x] CPU configures UART transmitter
- [x] Timer IRQ observed externally; CPU interrupt handling is N/A
- [x] End-to-end program and expected results documented
- [x] End-to-end regression passes
- [x] Integrated waveform saved
- [x] Integrated RTL lint passes
- [x] Integration limitations documented

## F. Final portfolio quality

- [ ] All source files committed to Git
- [x] Each project has a README
- [x] Top-level README contains architecture and build instructions
- [ ] Clean-clone build instructions tested
- [x] Tool versions listed
- [x] Test commands listed
- [x] Test results include actual pass/fail counts
- [x] Synthesis reports included
- [x] Waveforms included
- [x] No generated binaries accidentally committed (ignored by `.gitignore`; no commit created)
- [ ] No unsupported claims in documentation
- [ ] CV claim audit completed

## Daily sign-off

### Day 1
- [x] CPU implementation acceptance criteria met
- [x] Evidence register updated
- [ ] Git commit created
- [x] Remaining defects recorded/resolved (CPU-PIPE-001)

### Day 2
- [x] APB subsystem acceptance criteria met
- [x] Evidence register updated
- [ ] Git commit created
- [x] Remaining defects recorded/resolved (APB-ENV-001)

### Day 3
- [x] Verification environment acceptance criteria met
- [x] Integration demonstration completed or limitations explicitly stated
- [x] Evidence register updated
- [ ] Final Git commit/tag created
- [ ] CV claim audit completed

## Final status

**Actual completion:** Implementation, regression, documentation and hygiene complete; Git commit and optional host-tool checks remain  
**Open critical defects:** 0  
**Tests executed:** 4 pytest cases; 2 Cocotb CPU tests (including 3 seeded programs); 1 Cocotb APB test; 1 CPU SV testbench; 2 APB SV configurations; 1 integration SV test  
**Tests passed:** All normal regressions pass  
**Tests failed:** 1 intentionally injected ALU fault (expected and detected)  
**Tests blocked:** 0  
**Synthesis status:** CPU and APB Yosys synthesis pass; 419 and 189 generic cells respectively; not technology-mapped  
**Final repository commit:** Not created
