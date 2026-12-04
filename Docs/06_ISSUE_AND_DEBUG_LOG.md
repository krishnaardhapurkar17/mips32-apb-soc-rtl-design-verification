# Issue and Debug Log

Use this file to preserve failures, root-cause analysis, fixes and regression evidence.

## Severity definitions

- **Critical:** Design cannot elaborate, core function is broken, or data corruption occurs.
- **High:** Required feature or key verification scenario fails.
- **Medium:** Edge case, warning, or nonessential feature issue.
- **Low:** Documentation, style, or minor usability issue.

## Open issues

| Issue ID | Date | Project | Severity | Summary | Status | Owner |
|---|---|---|---|---|---|---|
| APB-ENV-001 | 2026-12-04 | APB | Medium | RTL validation tools were unavailable during initial environment check | Resolved | N/A |
| CPU-PIPE-001 | 2026-12-04 | CPU | High | A dependent load used stale ID/EX operands after a preceding memory wait | Resolved | N/A |

### APB-ENV-001 — APB validation tools unavailable

- **Project:** APB subsystem
- **Date/time:** 2026-12-04
- **Severity:** Medium
- **Affected module:** Validation environment
- **Git commit:** N/A (no commit created)
- **Tool/version:** Ubuntu 26.04.1 LTS in WSL2; Python 3.14.4 detected
- **Reproduction command:** From `02_AMBA_APB_SOC`, run `make test`
- **Test/seed:** Directed APB testbench; initial attempt blocked, subsequent runs passed in both wait configurations
- **Expected behavior:** Simulation, lint and synthesis commands execute and produce their registered evidence.
- **Observed behavior:** Initial `make test` returned `make: command not found`; tools were later found and validated in Ubuntu-26.04.
- **Failure log:** Initial command output was returned to the session; successful logs are `02_AMBA_APB_SOC/build/apb_sim.log`, `verilator_lint.log` and `yosys_synth.log`.

#### Root-cause analysis

The initial tool check found no Make or RTL tools on PATH. On the subsequent check, the tools were available; no package installation was performed in this session.

#### Fix

No further environment fix was needed after the tools became available. The project validation targets were rerun successfully.

#### Regression

- [x] Original test now passes at zero and two wait cycles
- [x] Lint and synthesis complete
- [x] Evidence register updated

### CPU-PIPE-001 — ID/EX operand stale during data-memory wait

- **Project:** CPU
- **Date/time:** 2026-12-04
- **Severity:** High
- **Affected module:** `01_MIPS32_PIPELINED_CPU/rtl/mips32_cpu.sv`
- **Git commit:** N/A
- **Tool/version:** Icarus Verilog 12.0; Cocotb 2.1.0; Python 3.14
- **Reproduction command:** `cd 03_RTL_VERIFICATION && make cpu`
- **Test/seed:** Directed architectural scoreboard, seed `0xC0FFEE`; first RAM request held for three wait cycles
- **Expected behavior:** A load following the stalled store uses base register `r20=0x1000`.
- **Observed behavior:** The load request used address `0x00000000`, causing the expected data-interface exception.
- **Failure log:** The initial failing output was surfaced in the Cocotb run but was not retained as a separate file; the corrected passing run is `03_RTL_VERIFICATION/results/cpu_results.xml`.
- **Waveform/counterexample:** The request mismatch is now checked on every commit and request by the directed scoreboard.

#### Root-cause analysis

The load's ID/EX source operand was captured before the preceding ADDI result reached writeback. While the older store waited in EX/MEM, the pipeline held ID/EX but cleared MEM/WB valid; it did not refresh the dependent operand from the writeback value that was written during the stall.

#### Fix

During a data-memory stall, the CPU now refreshes matching ID/EX source operands from a valid MEM/WB register write. The change is limited to the held ID/EX instruction and preserves the request/ready contract.

#### Regression

- [x] Original variable-wait directed test now passes
- [x] Related seeded CPU scoreboards pass
- [x] CPU lint and synthesis complete
- [x] Integrated SoC regression passes
- [x] Evidence register updated
- [ ] Fix committed

- **Fix commit:** N/A
- **Regression evidence ID:** E-017 (test); E-030 (RTL fix)

## Issue record template

### ISSUE-XXX — Short title

- **Project:**
- **Date/time:**
- **Severity:**
- **Affected module:**
- **Git commit:**
- **Tool/version:**
- **Reproduction command:**
- **Test/seed:**
- **Expected behavior:**
- **Observed behavior:**
- **Failure log:**
- **Waveform/counterexample:**

#### Root-cause analysis

Describe the actual root cause. Do not write only “logic bug”.

#### Fix

Describe the code/design change and why it resolves the cause.

#### Regression

- [ ] Original failing test now passes
- [ ] Related tests pass
- [ ] No new lint errors
- [ ] Synthesis/elaboration passes
- [ ] Evidence register updated
- [ ] Fix committed

- **Fix commit:**
- **Regression evidence ID:**

## Debug procedure

1. Reproduce the failure with a fixed seed and exact command.
2. Identify the earliest divergence between expected and actual behavior.
3. Inspect relevant signals in the waveform.
4. Check reset, enables, valid/ready handshakes and cycle alignment.
5. Determine whether the defect is in DUT, testbench, reference model or assumptions.
6. Fix the root cause, not merely the observed symptom.
7. Re-run the failing test and relevant regression.
8. Preserve the original failure log and corrected result.
