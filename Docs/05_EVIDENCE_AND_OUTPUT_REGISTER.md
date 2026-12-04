# Evidence and Output Register

**Rule:** Every important output must be registered here. A checkbox in the master tracker is not sufficient evidence by itself.

## Evidence naming convention

Use:
`<PROJECT>_<CATEGORY>_<NNN>_<SHORT_DESCRIPTION>.<ext>`

Examples:
- `CPU_LINT_001_verilator.log`
- `CPU_SIM_004_load_use_stall.vcd`
- `APB_SIM_003_gpio_write_read.vcd`
- `DV_REG_001_regression_summary.json`
- `CPU_SYN_001_yosys_stat.txt`

## Evidence categories

| Code | Category |
|---|---|
| ARCH | Architecture/specification |
| RTL | RTL source snapshot or commit |
| LINT | Lint output |
| SIM | Simulation output |
| WAVE | Waveform |
| ASSERT | Assertion result |
| COV | Coverage result |
| FORMAL | Formal verification result |
| SYN | Synthesis output |
| STA | Static timing result |
| REG | Regression result |
| DOC | Documentation |
| DEFECT | Failure reproduction/debug evidence |

## Evidence register

| ID | Project | Category | File/path | Command/test | Result | Commit | Notes |
|---|---|---|---|---|---|---|---|
| E-001 | Environment | DOC | `02_AMBA_APB_SOC/build/toolchain_versions.log` | `date -Is; uname -a; python3 --version; git --version; make --version; verilator --version; iverilog -V; yosys -V` | Partial | N/A | Ubuntu/WSL and APB validation tools captured; other environment checklist items remain |
| E-002 | CPU | ARCH | `Docs/03_PROJECT_1_MIPS32_CPU_SPEC.md` | Frozen subset, pipeline, exception and memory contract | Pass | N/A | Includes datapath diagram and limits |
| E-003 | CPU | LINT | `01_MIPS32_PIPELINED_CPU/build/verilator_lint.log` | `make lint` (Verilator 5.032, `--Wall`) | Pass | N/A | No warnings |
| E-004 | CPU | SIM | `01_MIPS32_PIPELINED_CPU/build/cpu_sim.log` | `make test` | Pass | N/A | Mixed program plus overflow, illegal and alignment scenarios |
| E-005 | CPU | WAVE | `01_MIPS32_PIPELINED_CPU/build/mips32_cpu.vcd` | ALU forwarding scenario | Saved | N/A | Captured by CPU testbench |
| E-006 | CPU | WAVE | `01_MIPS32_PIPELINED_CPU/build/mips32_cpu.vcd` | Load-use stall scenario | Saved | N/A | Captured by CPU testbench |
| E-007 | CPU | WAVE | `01_MIPS32_PIPELINED_CPU/build/mips32_cpu.vcd` | Branch flush scenario | Saved | N/A | Captured by CPU testbench |
| E-008 | CPU | SYN | `01_MIPS32_PIPELINED_CPU/build/yosys_synth.log` | `make synth` (Yosys 0.52) | Pass | N/A | 419 generic cells; expected register-array lowering warning; 0 check problems |
| E-009 | APB | ARCH | `Docs/04_PROJECT_2_APB_SOC_SPEC.md` | Frozen APB3-style profile, address map and register map | Pass | N/A | Defaults confirmed by user |
| E-010 | APB | SIM | `02_AMBA_APB_SOC/build/apb_sim.log` | `make test` (WAIT=0 and WAIT=2) | Pass | N/A | 31 transactions per configuration |
| E-011 | APB | WAVE | `02_AMBA_APB_SOC/build/apb_soc_wait2.vcd`; `02_AMBA_APB_SOC/build/apb_soc_zero_wait.vcd` | APB setup/access/wait transactions | Saved | N/A | Captured by directed testbench |
| E-012 | APB | SIM | `02_AMBA_APB_SOC/build/apb_sim.log` | GPIO DATA/DIR/INPUT/reset tests | Pass | N/A | Includes synchronized input and invalid writes |
| E-013 | APB | SIM | `02_AMBA_APB_SOC/build/apb_sim.log` | UART 8-N-1 frame and busy tests | Pass | N/A | Divisor set to four cycles/bit in test |
| E-014 | APB | SIM | `02_AMBA_APB_SOC/build/apb_sim.log` | Timer one-shot/periodic expiry and IRQ clear | Pass | N/A | Includes W1C and periodic-enable checks |
| E-015 | APB | SYN | `02_AMBA_APB_SOC/build/yosys_synth.log` | `make synth` (Yosys 0.52) | Pass | N/A | Generic synthesis, 189 cells; check reports zero problems |
| E-016 | DV | DOC | `Docs/07_VERIFICATION_PLAN.md` | Verification architecture, checks, coverage definitions and limitations | Pass | N/A | Python/Cocotb assertions; no standalone SVA/formal suite |
| E-017 | DV | REG | `03_RTL_VERIFICATION/results/cpu_results.xml` | `make cpu` | Pass | N/A | Two Cocotb tests; directed test and three 32-instruction seeded programs |
| E-018 | DV | REG | `03_RTL_VERIFICATION/results/apb_results.xml` | `make apb` | Pass | N/A | One Cocotb APB test; GPIO, UART, timer, errors and two wait cycles |
| E-019 | DV | ASSERT | `03_RTL_VERIFICATION/cocotb_cpu/test_cpu_cocotb.py`; `cocotb_apb/test_apb_cocotb.py` | Request/control stability and scoreboard assertions | Pass | N/A | Executable simulation checks, not formal properties |
| E-020 | DV | COV | `03_RTL_VERIFICATION/results/cpu_coverage.json`; `apb_coverage.json` | Cocotb regression | Pass | N/A | Seeded semantic counters and exercised APB scenarios; no percentage claimed |
| E-021 | DV | REG | `03_RTL_VERIFICATION/build/fault_injection/fault_injection.log`; `normal_after_fault.log`; `results/fault_recovery_results.xml` | `make fault-injection` | Pass | N/A | ALU bit-flip is detected; normal directed CPU test passes afterward |
| E-022 | Integration | SIM | `04_INTEGRATED_SOC/build/integrated_soc.log` | `make test` | Pass | N/A | CPU program exercises RAM, GPIO, UART and timer |
| E-023 | Integration | WAVE | `04_INTEGRATED_SOC/build/integrated_soc.vcd` | `make test` | Saved | N/A | CPU-to-RAM/APB traffic and peripheral outputs |
| E-024 | Portfolio | DOC | `README.md`; `Docs/09_CV_CLAIM_AUDIT.md` | Project READMEs and claim audit | Pass | N/A | Scope and unsupported claims are explicit |
| E-025 | APB | RTL | `02_AMBA_APB_SOC/rtl/` | SystemVerilog subsystem modules | Pass | N/A | GPIO, UART TX, timer and APB top-level |
| E-026 | APB | SIM | `02_AMBA_APB_SOC/tb/tb_apb_soc.sv` | `make test` | Pass | N/A | 31 transfers pass in each of WAIT=0 and WAIT=2 runs |
| E-027 | APB | LINT | `02_AMBA_APB_SOC/build/verilator_lint.log` | `make lint` (Verilator 5.032, `--Wall`) | Pass | N/A | No warnings |
| E-028 | APB | SYN | `02_AMBA_APB_SOC/build/yosys_synth.log` | `make synth` (Yosys 0.52) | Pass | N/A | 189 generic cells; no reported problems |
| E-029 | CPU | RTL | `01_MIPS32_PIPELINED_CPU/rtl/` | Five-stage CPU implementation | Pass | N/A | ALU, decoder, register file and core |
| E-030 | CPU | RTL | `01_MIPS32_PIPELINED_CPU/rtl/mips32_cpu.sv`; `Docs/06_ISSUE_AND_DEBUG_LOG.md` | Variable-wait dependent-load correction | Pass | N/A | Refreshes matching ID/EX source operands when MEM/WB writes during a data stall (CPU-PIPE-001) |
| E-031 | DV | REG | `03_RTL_VERIFICATION/results/python_model_results.xml` | `make unit` | Pass | N/A | Four pytest cases for model semantics and program generation |
| E-032 | Environment | DOC | `~/rtl_portfolio_venv`; `03_RTL_VERIFICATION/requirements.txt` | Cocotb/pytest installation and imports | Pass | N/A | Cocotb 2.1.0; pytest 9.2.0; Python 3.14 |
| E-033 | Integration | RTL | `04_INTEGRATED_SOC/rtl/`; `04_INTEGRATED_SOC/program.hex` | CPU/APB bridge and integrated top | Pass | N/A | 4 KiB RAM, ROM, APB bridge and peripheral subsystem |
| E-034 | Integration | SIM | `04_INTEGRATED_SOC/build/integrated_soc.log` | Icarus end-to-end simulation | Pass | N/A | Includes GPIO output and readback, timer status/IRQ, RAM round-trip and UART `0xA6` |
| E-035 | Integration | WAVE | `04_INTEGRATED_SOC/build/integrated_soc.vcd` | Icarus end-to-end simulation | Saved | N/A | Full integration trace |
| E-036 | Portfolio | DOC | `Docs/00_MASTER_TRACKER.md`; `Docs/05_EVIDENCE_AND_OUTPUT_REGISTER.md`; `Docs/09_CV_CLAIM_AUDIT.md` | Status and claim audit | Pass | N/A | Updated from executed test/synthesis outputs |
| E-037 | Integration | LINT | `04_INTEGRATED_SOC/build/verilator_lint.log` | `make lint` (Verilator 5.032, `--Wall`) | Pass | N/A | Integrated CPU/APB/bridge top; no warnings |

Add rows as necessary. Never overwrite an earlier failed result; preserve it and register the corrected run separately.

## Per-run record template

Copy for every important simulation or synthesis run:

```text
Run ID:
Date/time:
Project:
Git commit:
Tool and version:
Command:
Test name:
Random seed:
Expected result:
Actual result:
Pass count:
Fail count:
Warnings:
Output files:
Waveform:
Conclusion:
Known limitations:
```

## Test result summary

| Run ID | Test suite | Seed | Executed | Passed | Failed | Skipped | Log |
|---|---|---:|---:|---:|---:|---:|---|
| CPU-DIR-001 | CPU directed program and exception scenarios | N/A | 4 | 4 | 0 | 0 | `01_MIPS32_PIPELINED_CPU/build/cpu_sim.log` |
| APB-DIR-001 | Directed APB, WAIT=0 and WAIT=2 | N/A | 62 | 62 | 0 | 0 | `02_AMBA_APB_SOC/build/apb_sim.log` |
| PY-MOD-001 | Independent Python model tests | N/A | 4 | 4 | 0 | 0 | `03_RTL_VERIFICATION/results/python_model_results.xml` |
| CPU-COT-001 | CPU Cocotb architectural scoreboard | `0xC0FFEE`, `0x1234`, `0x5EED` | 2 test cases / 4 programs | 2 | 0 | 0 | `03_RTL_VERIFICATION/results/cpu_results.xml` |
| APB-COT-001 | APB Cocotb model/protocol checks | `0xA11CE` | 1 | 1 | 0 | 0 | `03_RTL_VERIFICATION/results/apb_results.xml` |
| FI-001 | Injected ALU corruption | `0xC0FFEE` | 1 fault + 1 recovery | 1 expected detection + 1 | 0 unexpected | 0 | `03_RTL_VERIFICATION/build/fault_injection/` |
| SOC-E2E-001 | Integrated CPU/APB demonstration | N/A | 1 | 1 | 0 | 0 | `04_INTEGRATED_SOC/build/integrated_soc.log` |

## Synthesis result summary

| Project/top | Tool/version | Generic cells | Sequential cells | Warnings | Log path |
|---|---|---:|---:|---|---|
| CPU / `mips32_cpu` | Yosys 0.52 | 419 | 74 | One expected register-array lowering warning; `check` reports 0 problems | `01_MIPS32_PIPELINED_CPU/build/yosys_synth.log` |
| APB / `apb_soc` | Yosys 0.52 | 189 | 16 | None; `check` reports 0 problems | `02_AMBA_APB_SOC/build/yosys_synth.log` |

Do not call generic cell counts silicon area. Record the target/library and mapping flow if technology-specific area is later measured.

## Formal proof register

| Property ID | Property | Engine | Bound/mode | Result | Counterexample path |
|---|---|---|---|---|---|
|  |  |  |  |  |  |

Distinguish bounded model checking from an unbounded proof. Record assumptions and constraints. A proof is only as meaningful as its environment and assumptions.

## Coverage register

| Coverage item | Definition/denominator | Covered | Percentage | Exclusions |
|---|---|---:|---:|---|
| Instruction coverage | CPU semantic-operation counters in directed plus three seeded programs | Counts in `cpu_coverage.json` | Not calculated | No NOP, interrupt/jump, or unsupported opcode bins |
| ALU operation coverage | ADD/SUB/AND/OR/XOR and implemented immediate logic counters | Counts in `cpu_coverage.json` | Not calculated | No performance/latency bins |
| Hazard scenario coverage | Debug load-use stall and branch-flush counters | 1 load-use; 2 branch flushes in directed case | Not calculated | Forwarding not separately counted; random programs are arithmetic-only |
| Branch outcome coverage | BEQ/BNE taken/not-taken model bins | BEQ taken/not-taken; BNE taken in directed case | Not calculated | BNE-not-taken not exercised |
| APB transaction coverage | 48 GPIO register operations plus timer/UART/error scenarios | Defined scenario list in `apb_coverage.json` | Not calculated | Fixed two-wait Cocotb profile |
| Peripheral register coverage | GPIO DATA/DIR/INPUT; UART TXDATA/STATUS/CTRL/BAUDDIV; timer COMPARE/CTRL/STATUS | Covered in Cocotb and SV regressions | Not calculated | Not every register has both read and write access |

Never report a percentage without stating what was counted and what was excluded.
