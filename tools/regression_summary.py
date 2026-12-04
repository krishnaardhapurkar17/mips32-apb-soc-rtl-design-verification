import glob
import os
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "03_RTL_VERIFICATION" / "results"
RESULTS.mkdir(parents=True, exist_ok=True)
failed = []
summary = []

for xml_path in sorted(glob.glob(str(RESULTS / "*.xml"))):
    try:
        root = ET.parse(xml_path).getroot()
    except Exception as exc:
        failed.append(f"{xml_path}: unreadable XML ({exc})")
        continue
    failures = int(root.attrib.get("failures", root.attrib.get("fail", 0)))
    errors = int(root.attrib.get("errors", 0))
    name = os.path.basename(xml_path)
    status = "PASS" if failures == 0 and errors == 0 else "FAIL"
    summary.append(f"{status}: {name}")
    if status == "FAIL":
        failed.append(name)

report = RESULTS / "regression_summary.txt"
report.write_text("\n".join(summary + [
    "FINAL: " + ("PASS" if not failed else "FAIL"),
]) + "\n", encoding="utf-8")
print("\n".join(summary))
print("FINAL: " + ("PASS" if not failed else "FAIL"))
sys.exit(1 if failed else 0)
