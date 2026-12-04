# CV Claim Audit

## Purpose

Prevent unsupported or exaggerated claims in the CV, LinkedIn profile, GitHub README and interview.

## Claim-to-evidence matrix

| Possible claim | Evidence required before using |
|---|---|
| Designed a five-stage pipelined processor | RTL, architecture, pipeline simulation |
| Implemented forwarding | Dependency test and waveform |
| Implemented hazard detection | Load-use test and waveform |
| Implemented branch handling | Taken/not-taken and flush tests |
| Designed APB peripheral subsystem | RTL, address/register map, transaction tests |
| Implemented GPIO | Register read/write tests |
| Implemented UART | Serial-frame test and waveform |
| Implemented timer/interrupt | Expiry and interrupt tests |
| Developed SystemVerilog assertions | Native procedural assertions instantiated in CPU/APB testbenches; Icarus limitations documented |
| Added assertion-style Python/Cocotb checks | Driver/scoreboard checks and regression result |
| Developed a scoreboard | Independent reference model and mismatch demonstration |
| Developed constrained-random verification | Random generator, seeds and run logs |
| Achieved X% functional coverage | Coverage model, denominator and report |
| Performed formal verification | Property, assumptions, engine, mode and proof result |
| Synthesized RTL using Yosys | Reproducible synthesis script and log |
| Performed static timing analysis | Constraints, timing report and tool/version |
| Achieved timing closure | Complete, credible timing flow and sign-off criteria |
| Used UVM | Actual UVM implementation and compatible simulator run |
| MIPS32 compliant | Compliance scope and evidence against applicable architecture requirements |

## Safe wording while scope is limited

Prefer:
- “MIPS32-compatible processor implementing a defined instruction subset”
- “APB-based peripheral subsystem”
- “SystemVerilog and Cocotb-based verification environment”
- “Directed and seeded randomized tests”
- “Python/Cocotb checks for selected pipeline and bus properties”
- “Generic RTL synthesis using Yosys”

Avoid unless fully justified:
- “Fully MIPS32 compliant”
- “Production-grade”
- “UVM-based” when no UVM environment exists
- “100% verified”
- “Formal proof of the entire design”
- “ASIC sign-off”
- “Timing closure” based only on generic synthesis

## Final CV bullet approval

### Project 1
- [x] All claimed CPU features implemented
- [x] Tests and evidence support every feature
- [x] Instruction subset is stated accurately
- [x] No unsupported compliance claim

Approved wording:

> Implemented and verified a five-stage MIPS32-compatible instruction-subset CPU with forwarding, load-use handling, branch flushes, and a request/ready memory interface using SystemVerilog and Cocotb.

### Project 2
- [x] APB profile/features accurately described
- [x] Peripherals claimed are implemented and tested
- [x] Register map and protocol evidence exist

Approved wording:

> Designed an APB3-style peripheral subsystem with GPIO, UART TX, and timer/IRQ; verified 31 transactions at both zero and two wait cycles and added a CPU-to-APB integration demo.

### Project 3
- [x] Verification architecture exists
- [x] Scoreboard uses independent expected results
- [x] Random tests are reproducible
- [x] Python/Cocotb checks and scenario counters are evidenced
- [x] UVM is not claimed

Approved wording:

> Built a Python/Cocotb verification environment with an independent CPU model, commit scoreboard, seeded programs, APB reference checks, and an ALU fault-injection test that demonstrates checker sensitivity.

No SystemVerilog covergroups, UVM, formal proof, full MIPS32 compliance, full AMBA compliance, technology-mapped area, or timing closure is claimed.

## Interview defense checklist

For every feature on the CV, be able to explain:
1. Why the feature is needed.
2. Its architecture and interface.
3. The relevant RTL implementation.
4. The most important corner case.
5. How it was verified.
6. A bug encountered and how it was debugged.
7. Its known limitations.
