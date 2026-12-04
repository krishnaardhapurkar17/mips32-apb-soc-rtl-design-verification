import shutil
import subprocess
from pathlib import Path


ROOT = Path(__file__).resolve().parent
WORKSPACE = ROOT.parent
FAULT_ROOT = ROOT / "build" / "fault_injection"
FAULT_RTL = FAULT_ROOT / "rtl"
FAULT_SIM = FAULT_ROOT / "sim"
FAULT_LOG = FAULT_ROOT / "fault_injection.log"
NORMAL_LOG = FAULT_ROOT / "normal_after_fault.log"
ALU_FILE = "mips32_alu.sv"
ORIGINAL_ADD = "result_o = operand_a_i + operand_b_i;"
FAULTY_ADD = "result_o = (operand_a_i + operand_b_i) ^ 32'd1;"


def run_cpu_test(
    faulted: bool, recovery: bool = False
) -> subprocess.CompletedProcess:
    command = [
        "make",
        "-C",
        "cocotb_cpu",
        "SIM=icarus",
        "COCOTB_TEST_FILTER=directed_architectural_scoreboard",
    ]
    if faulted:
        command.extend(
            [
                f"CPU_RTL_DIR=../build/fault_injection/rtl",
                f"SIM_BUILD=../build/fault_injection/sim",
                "COCOTB_RESULTS_FILE=../results/fault_injection_results.xml",
            ]
        )
    elif recovery:
        command.append("COCOTB_RESULTS_FILE=../results/fault_recovery_results.xml")
    return subprocess.run(
        command,
        cwd=ROOT,
        text=True,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        check=False,
    )


def main() -> None:
    source_rtl = WORKSPACE / "01_MIPS32_PIPELINED_CPU" / "rtl"
    if FAULT_RTL.exists():
        shutil.rmtree(FAULT_RTL)
    if FAULT_SIM.exists():
        shutil.rmtree(FAULT_SIM)
    FAULT_RTL.mkdir(parents=True)

    for source in source_rtl.glob("*.sv"):
        shutil.copy2(source, FAULT_RTL / source.name)

    alu_path = FAULT_RTL / ALU_FILE
    alu_text = alu_path.read_text(encoding="utf-8")
    if alu_text.count(ORIGINAL_ADD) != 1:
        raise RuntimeError("Could not uniquely locate the ALU ADD operation")
    alu_path.write_text(alu_text.replace(ORIGINAL_ADD, FAULTY_ADD), encoding="utf-8")

    fault_result = run_cpu_test(faulted=True)
    FAULT_LOG.parent.mkdir(parents=True, exist_ok=True)
    FAULT_LOG.write_text(fault_result.stdout, encoding="utf-8")
    if fault_result.returncode == 0:
        raise RuntimeError("The scoreboard did not detect the injected ALU fault")
    if "register data mismatch" not in fault_result.stdout:
        raise RuntimeError(
            "The injected run failed for an unexpected reason; inspect "
            f"{FAULT_LOG}"
        )

    normal_result = run_cpu_test(faulted=False, recovery=True)
    NORMAL_LOG.write_text(normal_result.stdout, encoding="utf-8")
    if normal_result.returncode != 0:
        raise RuntimeError(
            "The unmodified CPU regression failed after fault injection; inspect "
            f"{NORMAL_LOG}"
        )

    with FAULT_LOG.open("a", encoding="utf-8") as log_file:
        log_file.write(
            "\nExpected outcome: injected ADD-result corruption was detected "
            "by the architectural scoreboard.\n"
        )
    shutil.rmtree(FAULT_RTL)
    shutil.rmtree(FAULT_SIM)
    print(f"PASS: injected ALU fault detected; normal regression passed.")
    print(f"Failure log: {FAULT_LOG.relative_to(ROOT)}")
    print(f"Recovery log: {NORMAL_LOG.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
