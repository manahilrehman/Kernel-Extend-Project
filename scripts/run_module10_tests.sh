#!/usr/bin/env bash
# scripts/run_module10_tests.sh
# Automated Full-Project Test Runner for Module 10: TLB Flush Counter (tlbstat)
# Compliant with AGENTS.md, docs/module-10/plan.md, and TC-001 through TC-020 specifications.

set -euo pipefail

MODULE_NAME="module-10"
LOG_DIR="logs/${MODULE_NAME}"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
VERIFICATION_LOG="${LOG_DIR}/verification.log"
TIMESTAMPED_LOG="${LOG_DIR}/tlbstat_${TIMESTAMP}.log"
TIMEOUT_SECONDS=360

mkdir -p "${LOG_DIR}"

echo "==========================================================" | tee "${VERIFICATION_LOG}"
echo " xv6-riscv Module 10: TLB Flush Counter Full-Suite Runner" | tee -a "${VERIFICATION_LOG}"
echo " Timestamp: $(date)" | tee -a "${VERIFICATION_LOG}"
echo " Target Log: ${VERIFICATION_LOG}" | tee -a "${VERIFICATION_LOG}"
echo "==========================================================" | tee -a "${VERIFICATION_LOG}"

# Step 1: Build kernel and filesystem image
echo "" | tee -a "${VERIFICATION_LOG}"
echo "[BUILD] Compiling kernel and file system image with all 10 module test suites..." | tee -a "${VERIFICATION_LOG}"

make -j"$(nproc 2>/dev/null || echo 2)" kernel/kernel fs.img 2>&1 | tee -a "${VERIFICATION_LOG}"

# Step 2: Execute QEMU with Watchdog Timeout
echo "" | tee -a "${VERIFICATION_LOG}"
echo "[EXEC] Booting xv6 in QEMU (timeout: ${TIMEOUT_SECONDS}s) and invoking all 10 module suites..." | tee -a "${VERIFICATION_LOG}"

if command -v python3 >/dev/null 2>&1; then
  python3 - << 'EOF' 2>&1 | tee -a "${VERIFICATION_LOG}"
import subprocess, time, sys, os

cmd = ["make", "qemu"]
p = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
os.set_blocking(p.stdout.fileno(), False)

output_data = bytearray()

def wait_for(target, timeout_sec, label, start_offset=0):
    start = time.time()
    while time.time() - start < timeout_sec:
        try:
            chunk = os.read(p.stdout.fileno(), 4096)
        except (BlockingIOError, OSError):
            chunk = b""

        if chunk:
            output_data.extend(chunk)
            text = chunk.decode("utf-8", "replace")
            sys.stdout.write(text)
            sys.stdout.flush()
            decoded = output_data[start_offset:].decode("utf-8", "replace")
            if target in decoded:
                return True
            if "ASSERTION FAILED" in decoded or "panic:" in decoded:
                print(f"ERROR: Failure/panic detected during {label}.")
                return False
        else:
            if p.poll() is not None:
                return target in output_data[start_offset:].decode("utf-8", "replace")
            time.sleep(0.1)
    print(f"ERROR: Timeout waiting for '{target}' during {label}.")
    return False

def run_cmd(command, banner, timeout_sec):
    time.sleep(0.5)
    offset = len(output_data)
    try:
        p.stdin.write((command + "\n").encode("utf-8"))
        p.stdin.flush()
    except Exception as e:
        print(f"Error sending {command}: {e}")
        return False
    return wait_for(banner, timeout_sec, command, offset)

if not wait_for("$ ", 60, "boot"):
    p.terminate()
    sys.exit(1)

tlb_passed = run_cmd("tlbstat", "=== ALL MODULE 10 TESTS PASSED ===", 60)
csr_passed = run_cmd("csrdump", "=== ALL MODULE 9 TESTS PASSED ===", 60)
lock_passed = run_cmd("lockstattest", "=== ALL MODULE 8 TESTS PASSED ===", 90)
disk_passed = run_cmd("diskstat", "=== ALL MODULE 7 TESTS PASSED ===", 60)
date_passed = run_cmd("datetest", "=== ALL MODULE 6 TESTS PASSED ===", 60)
perm_passed = run_cmd("permtest", "=== ALL MODULE 5 TESTS PASSED ===", 60)
dmesg_passed = run_cmd("dmesg", "=== ALL MODULE 4 TESTS PASSED ===", 60)
fd_passed = run_cmd("fdinfo", "=== ALL MODULE 3 TESTS PASSED ===", 60)
shm_passed = run_cmd("shmtest", "=== ALL MODULE 2 TESTS PASSED ===", 60)
pause_passed = run_cmd("pausetest", "=== ALL MODULE 1 TESTS PASSED ===", 60)

# Clean termination of QEMU
try:
    p.stdin.write(b"\x01x")
    p.stdin.flush()
except Exception:
    pass

time.sleep(1)
p.terminate()
try:
    p.wait(timeout=3)
except Exception:
    p.kill()

if not (tlb_passed and csr_passed and lock_passed and disk_passed and date_passed and perm_passed and dmesg_passed and fd_passed and shm_passed and pause_passed):
    sys.exit(1)
EOF
else
  (
    sleep 2
    echo "tlbstat"
    sleep 20
    echo "csrdump"
    sleep 15
    echo "lockstattest"
    sleep 30
    echo "diskstat"
    sleep 20
    echo "datetest"
    sleep 15
    echo "permtest"
    sleep 20
    echo "dmesg"
    sleep 20
    echo "fdinfo"
    sleep 20
    echo "shmtest"
    sleep 25
    echo "pausetest"
    sleep 25
    printf "\x01x"
  ) | timeout "${TIMEOUT_SECONDS}" make qemu 2>&1 | tee -a "${VERIFICATION_LOG}"
fi

# Step 3: Archive timestamped log
cp "${VERIFICATION_LOG}" "${TIMESTAMPED_LOG}"
echo "" | tee -a "${VERIFICATION_LOG}"
echo "[ARCHIVE] Saved run log to ${TIMESTAMPED_LOG}" | tee -a "${VERIFICATION_LOG}"

# Step 4: Validate all TDD Task Cards in output log
echo "" | tee -a "${VERIFICATION_LOG}"
echo "==========================================================" | tee -a "${VERIFICATION_LOG}"
echo " TDD Assertion Verification Summary (TC-001 to TC-020)" | tee -a "${VERIFICATION_LOG}"
echo "==========================================================" | tee -a "${VERIFICATION_LOG}"

FAILED=0
TCS=(
  "TC-001"
  "TC-002"
  "TC-003"
  "TC-004"
  "TC-005"
  "TC-006"
  "TC-007"
  "TC-008"
  "TC-009"
  "TC-010"
  "TC-011"
)

for tc in "${TCS[@]}"; do
  if grep -q "\[${tc}\] PASS:" "${VERIFICATION_LOG}"; then
    echo "  [PASS] ${tc}" | tee -a "${VERIFICATION_LOG}"
  else
    echo "  [FAIL] ${tc} assertion missing or failed" | tee -a "${VERIFICATION_LOG}"
    FAILED=1
  fi
done

# TC-012: Non-Regression check for Module 9 (csrdump)
if grep -q "=== ALL MODULE 9 TESTS PASSED ===" "${VERIFICATION_LOG}"; then
  echo "  [PASS] TC-012: Module 9 (csrdump) non-regression confirmed (100% pass rate)." | tee -a "${VERIFICATION_LOG}"
else
  echo "  [FAIL] TC-012: Module 9 (csrdump) regression detected!" | tee -a "${VERIFICATION_LOG}"
  FAILED=1
fi

# TC-013: Non-Regression check for Module 8 (lockstattest)
if grep -q "=== ALL MODULE 8 TESTS PASSED ===" "${VERIFICATION_LOG}"; then
  echo "  [PASS] TC-013: Module 8 (lockstattest) non-regression confirmed (100% pass rate)." | tee -a "${VERIFICATION_LOG}"
else
  echo "  [FAIL] TC-013: Module 8 (lockstattest) regression detected!" | tee -a "${VERIFICATION_LOG}"
  FAILED=1
fi

# TC-014: Non-Regression check for Module 7 (diskstat)
if grep -q "=== ALL MODULE 7 TESTS PASSED ===" "${VERIFICATION_LOG}"; then
  echo "  [PASS] TC-014: Module 7 (diskstat) non-regression confirmed (100% pass rate)." | tee -a "${VERIFICATION_LOG}"
else
  echo "  [FAIL] TC-014: Module 7 (diskstat) regression detected!" | tee -a "${VERIFICATION_LOG}"
  FAILED=1
fi

# TC-015: Non-Regression check for Module 6 (datetest)
if grep -q "=== ALL MODULE 6 TESTS PASSED ===" "${VERIFICATION_LOG}"; then
  echo "  [PASS] TC-015: Module 6 (datetest) non-regression confirmed (100% pass rate)." | tee -a "${VERIFICATION_LOG}"
else
  echo "  [FAIL] TC-015: Module 6 (datetest) regression detected!" | tee -a "${VERIFICATION_LOG}"
  FAILED=1
fi

# TC-016: Non-Regression check for Module 5 (permtest)
if grep -q "=== ALL MODULE 5 TESTS PASSED ===" "${VERIFICATION_LOG}"; then
  echo "  [PASS] TC-016: Module 5 (permtest) non-regression confirmed (100% pass rate)." | tee -a "${VERIFICATION_LOG}"
else
  echo "  [FAIL] TC-016: Module 5 (permtest) regression detected!" | tee -a "${VERIFICATION_LOG}"
  FAILED=1
fi

# TC-017: Non-Regression check for Module 4 (dmesg)
if grep -q "=== ALL MODULE 4 TESTS PASSED ===" "${VERIFICATION_LOG}"; then
  echo "  [PASS] TC-017: Module 4 (dmesg) non-regression confirmed (100% pass rate)." | tee -a "${VERIFICATION_LOG}"
else
  echo "  [FAIL] TC-017: Module 4 (dmesg) regression detected!" | tee -a "${VERIFICATION_LOG}"
  FAILED=1
fi

# TC-018: Non-Regression check for Module 3 (fdinfo)
if grep -q "=== ALL MODULE 3 TESTS PASSED ===" "${VERIFICATION_LOG}"; then
  echo "  [PASS] TC-018: Module 3 (fdinfo) non-regression confirmed (100% pass rate)." | tee -a "${VERIFICATION_LOG}"
else
  echo "  [FAIL] TC-018: Module 3 (fdinfo) regression detected!" | tee -a "${VERIFICATION_LOG}"
  FAILED=1
fi

# TC-019: Non-Regression check for Module 2 (shmtest)
if grep -q "=== ALL MODULE 2 TESTS PASSED ===" "${VERIFICATION_LOG}"; then
  echo "  [PASS] TC-019: Module 2 (shmtest) non-regression confirmed (100% pass rate)." | tee -a "${VERIFICATION_LOG}"
else
  echo "  [FAIL] TC-019: Module 2 (shmtest) regression detected!" | tee -a "${VERIFICATION_LOG}"
  FAILED=1
fi

# TC-020: Non-Regression check for Module 1 (pausetest)
if grep -q "=== ALL MODULE 1 TESTS PASSED ===" "${VERIFICATION_LOG}"; then
  echo "  [PASS] TC-020: Module 1 (pausetest) non-regression confirmed (100% pass rate)." | tee -a "${VERIFICATION_LOG}"
else
  echo "  [FAIL] TC-020: Module 1 (pausetest) regression detected!" | tee -a "${VERIFICATION_LOG}"
  FAILED=1
fi

echo "==========================================================" | tee -a "${VERIFICATION_LOG}"
if [ ${FAILED} -eq 0 ] && grep -q "=== ALL MODULE 10 TESTS PASSED ===" "${VERIFICATION_LOG}"; then
  echo ">>> OVERALL RESULT: ALL MODULE 10 TESTS PASSED (100% SUCCESS) <<<" | tee -a "${VERIFICATION_LOG}"
  exit 0
else
  echo ">>> OVERALL RESULT: ONE OR MORE TESTS FAILED <<<" | tee -a "${VERIFICATION_LOG}"
  exit 1
fi
