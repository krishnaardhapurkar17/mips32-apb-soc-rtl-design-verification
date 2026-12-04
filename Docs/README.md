# GlobalFoundries–MIPS RTL Design & Verification Portfolio

**Purpose:** A three-day, open-source-tool portfolio sprint targeting an RTL Design and Design Verification Intern role.

This documentation pack is the project control system. It defines scope, architecture, implementation tasks, verification requirements, acceptance criteria, evidence capture, and CV-claim controls.

## Portfolio deliverables

1. **Project 1 — MIPS32 Five-Stage Pipelined CPU**
2. **Project 2 — AMBA APB Peripheral Subsystem**
3. **Project 3 — RTL Verification Environment**
4. **Integration deliverable — CPU-to-memory-mapped-peripheral demonstration**

The first three are separately documented projects. The integration deliverable demonstrates that the blocks can work together.

## Truthfulness and completion policy

- A task is complete only when its stated acceptance evidence exists.
- Compilation is not functional verification.
- A test passing once is not proof of complete correctness.
- Record tool versions, commands, test seeds, pass/fail counts, and known limitations.
- Do not claim UVM, MIPS32 ISA compliance, full protocol compliance, formal proof, or timing closure unless the corresponding implementation and evidence genuinely support the claim.
- Use the phrase **MIPS32-compatible instruction subset** unless full architectural compliance has been demonstrated.

## How to use this pack

1. Open `00_MASTER_TRACKER.md`.
2. Update checkboxes as work is completed.
3. Add every meaningful output to `05_EVIDENCE_AND_OUTPUT_REGISTER.md`.
4. Record defects in `06_ISSUE_AND_DEBUG_LOG.md`.
5. Do not mark a deliverable complete until its acceptance criteria pass.
6. At the end, review `09_CV_CLAIM_AUDIT.md` before writing CV bullets.

## Suggested repository layout

```text
SEMICONDUCTOR_RTL_PORTFOLIO/
├── 01_MIPS32_PIPELINED_CPU/
├── 02_AMBA_APB_SOC/
├── 03_RTL_VERIFICATION/
├── 04_INTEGRATED_SOC/
├── Docs/
│   ├── README.md
│   ├── 00_MASTER_TRACKER.md
│   ├── 01_THREE_DAY_EXECUTION_PLAN.md
│   ├── 02_TOOLCHAIN_AND_ENVIRONMENT.md
│   ├── 03_PROJECT_1_MIPS32_CPU_SPEC.md
│   ├── 04_PROJECT_2_APB_SOC_SPEC.md
│   ├── 05_EVIDENCE_AND_OUTPUT_REGISTER.md
│   ├── 06_ISSUE_AND_DEBUG_LOG.md
│   ├── 07_VERIFICATION_PLAN.md
│   ├── 08_INTEGRATION_AND_FINAL_ACCEPTANCE.md
│   └── 09_CV_CLAIM_AUDIT.md
└── README.md
```

## Status legend

- `[ ]` Not started
- `[-]` In progress (use this manually; standard Markdown checkboxes do not define it)
- `[x]` Completed with evidence
- `BLOCKED` Cannot proceed; issue recorded
- `N/A` Deliberately excluded from the declared scope
