import json
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "03_RTL_VERIFICATION" / "results"


def load_json(name: str) -> dict:
    path = RESULTS / name
    if not path.exists():
        return {}
    with path.open("r", encoding="utf-8") as handle:
        return json.load(handle)


cpu = load_json("cpu_coverage.json")
apb = load_json("apb_coverage.json")
lines = [
    "# Functional Coverage Report",
    "",
    "Native SystemVerilog covergroups are not claimed: Icarus Verilog does not support",
    "SystemVerilog covergroup sampling in this environment.",
    "",
    "## Cocotb/Python coverage",
]

for name, value in sorted(apb.items()):
    lines.append(f"- APB {name}: `{value}`")
for name, value in sorted((cpu or {}).items()):
    if isinstance(value, dict):
        lines.append(f"- CPU coverage {name}: `{value}`")

report = RESULTS / "functional_coverage.md"
report.write_text("\n".join(lines) + "\n", encoding="utf-8")
print(report)
