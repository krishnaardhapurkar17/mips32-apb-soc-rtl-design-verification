# Toolchain and Environment Specification

## Target host

- Host OS: Windows 10/11
- Linux environment: WSL2
- Distribution: Ubuntu 26.04.1 LTS (confirmed in WSL2 on 2026-12-04; see `00_MASTER_TRACKER.md`)
- Editor: Visual Studio Code with WSL extension
- Project filesystem: current workspace is `/mnt/d/rtl project`; for larger builds, a Linux-home copy such as `~/SEMICONDUCTOR_RTL_PORTFOLIO` avoids Windows-mounted filesystem overhead.

Keep active source trees inside the WSL Linux filesystem rather than `/mnt/c` for better file-operation performance when choosing a project location. This workspace remains on the Windows-mounted D: drive so edits stay in the user's opened workspace.

## Tool inventory

| Tool | Intended use | Required? |
|---|---|---|
| WSL2 | Linux environment on Windows | Yes |
| Ubuntu 26.04 LTS | Build and EDA environment | Yes |
| VS Code + WSL | Editing/debugging | Yes |
| Verilator | Lint and simulation | Yes |
| Icarus Verilog | Independent simulation cross-check | Yes |
| GTKWave | VCD/FST waveform inspection | Yes |
| Yosys | RTL synthesis and statistics | Yes |
| Python 3 + venv | Automation/reference model | Yes |
| Cocotb | Python-driven HDL verification | Yes |
| pytest | Python test utilities | Yes |
| Git | Version control | Yes |
| GNU Make | Build automation | Yes |
| SymbiYosys | Formal verification flow | Recommended |
| SMT solver (e.g. Boolector or Z3) | Formal engine | If using SBY |
| Verible | SystemVerilog lint/format | Recommended |
| OpenSTA | Static timing analysis | Yes |
| OpenROAD | Physical implementation | Yes |

## Current environment check

- WSL distribution detected: `Ubuntu-26.04`, Ubuntu 26.04.1 LTS, WSL version 2.
- Python 3.14.4 is available in the distribution.
- Verified tools: GNU Make 4.4.1, Icarus Verilog 12.0, Verilator 5.032, Yosys 0.52, Python 3.14.4 and Git 2.53.0. Exact output is captured in `02_AMBA_APB_SOC/build/toolchain_versions.log`.
- Cocotb 2.1.0 and pytest 9.2.0 are installed in `~/rtl_portfolio_venv` and used by the shared regression.
- GTKWave, OpenSTA and OpenROAD remain unchecked; no waveform GUI or physical-design flow is claimed. SymbiYosys/solver and Verible are explicitly N/A for this project. Environment readiness remains in progress.

## Ubuntu package installation baseline

```bash
sudo apt update
sudo apt upgrade -y

sudo apt install -y \
  build-essential gcc g++ make cmake git curl wget unzip zip \
  python3 python3-pip python3-venv python3-dev \
  perl tcl flex bison autoconf gawk graphviz xdot pkg-config \
  libffi-dev libfl-dev libreadline-dev zlib1g-dev \
  libbz2-dev liblzma-dev

sudo apt install -y verilator iverilog gtkwave yosys
```

Create Python environment:

```bash
python3 -m venv ~/rtl_portfolio_venv
~/rtl_portfolio_venv/bin/python -m pip install -r \
  "/mnt/d/rtl project/03_RTL_VERIFICATION/requirements.txt"
```

Keep the virtual environment outside the workspace: Cocotb's simulator
makefiles do not handle the workspace path's spaces reliably.

## Toolchain validation

Run and save output:

```bash
{
  date -Is
  uname -a
  python3 --version
  git --version
  gcc --version | head -n 1
  verilator --version
  iverilog -V 2>&1 | head -n 2
  yosys -V
  make --version | head -n 1
  ~/rtl_portfolio_venv/bin/python -c "import cocotb, pytest; print('cocotb', cocotb.__version__); print('pytest', pytest.__version__)"
} 2>&1 | tee toolchain_versions.log
```

Record exact OS build and WSL version from PowerShell:

```powershell
winver
wsl --version
wsl --list --verbose
```

## Smoke test

Create `environment_test/counter.sv`:

```systemverilog
module counter (
    input  logic clk,
    input  logic rst,
    output logic [3:0] count
);
    always_ff @(posedge clk) begin
        if (rst)
            count <= 4'd0;
        else
            count <= count + 1'b1;
    end
endmodule
```

Run:

```bash
verilator --lint-only --Wall environment_test/counter.sv
iverilog -g2012 -s counter -o counter.out environment_test/counter.sv
yosys -p "read_verilog -sv environment_test/counter.sv; hierarchy -top counter; proc; opt; stat"
```

Capture terminal output and record results in the evidence register.

## Important simulator limitations

- Verilator is a fast compiled simulator and linter, but not every SystemVerilog language feature is supported.
- Icarus Verilog is useful for basic RTL simulation but is not a complete replacement for commercial SystemVerilog simulators.
- Do not assume full UVM class-library compatibility in this open-source toolchain.
- Use a SystemVerilog testbench plus Cocotb/Python reference model and scoreboard for this sprint.
- Confirm support for each construct before designing the testbench around it.

## Reproducibility

Record:
- tool name and version,
- OS/distribution version,
- command line,
- source revision/commit,
- random seed,
- test name,
- pass/fail result,
- generated report path.
