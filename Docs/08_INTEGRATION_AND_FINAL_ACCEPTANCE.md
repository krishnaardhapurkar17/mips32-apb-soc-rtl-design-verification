# Integration and Final Acceptance

## 1. Integration objective

Demonstrate that independently developed blocks can be integrated into a coherent system. The CPU and APB subsystem may be developed and verified separately first. The final integrated demo should only claim features actually connected and tested.

## 2. Implemented integrated architecture

```text
      +-----------+  instruction addr/data  +-----------+
      | MIPS CPU  |------------------------>| ROM       |
      | IF/ID/EX/ |                          +-----------+
      | MEM/WB    |
      +-----+-----+
            | data request/ready
            v
      +-----------+----------------------->+-----------+
      | Address   |                         | Data RAM  |
      | router    |                         +-----------+
      +-----+-----+
            | APB transaction
            v
      +-----------+       +-------------------------------+
      | APB       |------>| APB subsystem: GPIO/UART/Timer|
      | bridge    |       +----------------+--------------+
      +-----------+                        |
                                         IRQ out
```

The timer IRQ is observable at the SoC boundary; the CPU has no interrupt
input, vector, or handler.

## 3. Integration sequence

- [x] Freeze all module interfaces
- [x] Compile/elaborate each subsystem independently
- [x] Integrate CPU and instruction/data memory
- [x] Run a CPU program using arithmetic and memory instructions
- [x] Add bus bridge/interconnect
- [x] Connect GPIO and test memory-mapped write/read
- [x] Connect timer and test expiry/status readback
- [x] Connect UART and test serial output
- [x] Observe timer interrupt at the SoC boundary; CPU interrupt handling is N/A
- [x] Run end-to-end regression
- [x] Save waveform and final result log

## 4. Suggested end-to-end demo

Create a small program that:
1. Initializes a register with a known value.
2. Performs arithmetic.
3. Stores and reloads data.
4. Writes a GPIO output register.
5. Programs the timer.
6. Writes a byte to UART TX.
7. Reaches a known completion state.

The program is valid only if the CPU's implemented instruction subset can express it and the memory/bus architecture actually supports the accesses.

## 5. Final acceptance matrix

| Area | Required evidence | Pass condition |
|---|---|---|
| CPU elaboration/function | CPU SV and Cocotb regressions | Pass; commit scoreboard agrees |
| CPU hazards | Directed dependency, stall and branch checks | Pass; wait-state operand refresh is covered |
| APB protocol | APB SV/Cocotb regressions | Pass at zero/two waits; stable controls checked |
| GPIO | CPU writes/reads and APB model checks | Pass; output readback is `42` |
| UART | CPU/APB serial decode | Pass; transmitted frame is `0xA6` in the integrated demo |
| Timer | CPU/APB expiry and status checks | Pass; IRQ/status asserted and read by CPU |
| Verification | pytest, Cocotb, SV and fault-injection runs | Pass; injected fault fails, clean recovery passes |
| Assertions | Native procedural SVA plus Cocotb/Python and SV testbench checks | Pass; no formal property suite is claimed |
| Coverage | JSON scenario counters | Pass; definitions are described in the register |
| Synthesis | CPU and APB Yosys logs | Pass; generic counts only |
| Integrated lint | Verilator `--Wall` | Pass; `04_INTEGRATED_SOC/build/verilator_lint.log` |
| Documentation | Project READMEs and specs | Reproduction commands and limits documented |

### Completed integration configuration

The runnable implementation is in `04_INTEGRATED_SOC/`. It connects a
combinational instruction ROM, 4 KiB data RAM, CPU/APB bridge, GPIO, UART TX,
and timer. The fixed program stores and reloads RAM data, writes and reads GPIO,
programs the timer and reads its expiry status, sends `0xA6`, and loops at a
known PC. The integration test passes and saves a VCD and transcript in
`04_INTEGRATED_SOC/build/`. CPU interrupt handling remains out of scope.

## 6. Final release checklist

- [x] Repository has no accidental temporary files (generated simulator binaries are ignored)
- [ ] Source files are committed
- [x] Tool versions recorded
- [x] Build commands tested from a clean shell
- [x] Tests run from documented commands
- [x] Logs and waveforms linked from README/evidence register
- [x] Synthesis reports preserved
- [x] Known issues listed
- [x] Unsupported features listed
- [x] CV claims audited
- [ ] Final commit hash recorded
- [ ] Release tag created

## 7. Final release record

- Release/tag: Not created
- Commit: Not created
- Date: 2026-12-04
- Toolchain: Ubuntu 26.04.1 / Icarus 12.0 / Verilator 5.032 / Yosys 0.52 / Cocotb 2.1.0 / pytest 9.2.0
- CPU test summary: CPU SV test, 2 Cocotb tests and 3 seeded programs pass
- APB test summary: 31 transfers pass at WAIT=0 and WAIT=2; Cocotb APB test passes
- Verification test summary: 4 pytest cases; seeded and directed scoreboards pass; injected ALU fault detected
- Integrated test summary: Pass; 8 stores, GPIO readback 42, timer status/IRQ, UART `0xA6`
- Synthesis summary: CPU 419 generic cells; APB 189 generic cells; no technology mapping
- Open defects: None known
- Known limitations: No CPU interrupt handling, no formal property suite or native covergroups under Icarus, bounded ISA/APB profiles, generic synthesis only
- Final reviewer notes:
