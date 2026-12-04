import platform
import shutil
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "03_RTL_VERIFICATION" / "results"
RESULTS.mkdir(parents=True, exist_ok=True)


def version(command: str, args: list[str]) -> str:
    executable = shutil.which(command)
    if not executable:
        return f"{command}: missing"
    try:
        output = subprocess.check_output(
            [executable, *args], stderr=subprocess.STDOUT, text=True
        )
        return f"{command}: " + output.strip().splitlines()[0]
    except Exception as exc:
        return f"{command}: unknown ({exc})"


lines = [
    f"Platform: {platform.platform()}",
    version("iverilog", ["-V"]),
    version("verilator", ["--version"]),
    version("yosys", ["-V"]),
    version("python3", ["--version"]),
]
try:
    import cocotb
    lines.append(f"cocotb: {cocotb.__version__}")
except Exception:
    lines.append("cocotb: unknown")

(RESULTS / "tool_versions.txt").write_text(
    "\n".join(lines) + "\n", encoding="utf-8"
)
print("\n".join(lines))
