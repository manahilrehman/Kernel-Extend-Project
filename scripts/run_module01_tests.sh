#!/usr/bin/env bash
# scripts/run_module01_tests.sh
# Automated Test Runner for Module 1: Process Pause/Resume
# Compliant with AGENTS.md and TC-001 through TC-013 specifications.

set -euo pipefail

MODULE_NAME="module-01"
LOG_DIR="logs/${MODULE_NAME}"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
VERIFICATION_LOG="${LOG_DIR}/verification.log"
TIMESTAMPED_LOG="${LOG_DIR}/pausetest_${TIMESTAMP}.log"
TIMEOUT_SECONDS=120

mkdir -p "${LOG_DIR}"

echo "==========================================================" | tee "${VERIFICATION_LOG}"
echo " xv6-riscv Module 1: Process Pause/Resume Test Runner" | tee -a "${VERIFICATION_LOG}"
echo " Timestamp: $(date)" | tee -a "${VERIFICATION_LOG}"
echo " Target Log: ${VERIFICATION_LOG}" | tee -a "${VERIFICATION_LOG}"
echo "==========================================================" | tee -a "${VERIFICATION_LOG}"

# Step 1: Clean and Build Target
echo "" | tee -a "${VERIFICATION_LOG}"
echo "[BUILD] Compiling kernel and file system image with pausetest..." | tee -a "${VERIFICATION_LOG}"

make -j"$(nproc 2>/dev/null || echo 2)" kernel/kernel fs.img 2>&1 | tee -a "${VERIFICATION_LOG}"

# Step 2: Execute QEMU with Watchdog Timeout
echo "" | tee -a "${VERIFICATION_LOG}"
echo "[EXEC] Booting xv6 in QEMU (timeout: ${TIMEOUT_SECONDS}s) and invoking pausetest..." | tee -a "${VERIFICATION_LOG}"

if command -v python3 >/dev/null 2>&1; then
  python3 - << 'EOF' 2>&1 | tee -a "${VERIFICATION_LOG}"
import subprocess, time, sys, os

log_file = "logs/module-01/verification.log"
cmd = ["make", "qemu"]

p = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
os.set_blocking(p.stdout.fileno(), False)

# Wait for xv6 shell prompt "$ "
prompt_found = False
boot_start = time.time()
output_data = bytearray()

while time.time() - boot_start < 60:
    try:
        chunk = os.read(p.stdout.fileno(), 4096)
    except (BlockingIOError, OSError):
        chunk = b""
    
    if chunk:
        output_data.extend(chunk)
        text = chunk.decode("utf-8", "replace")
        sys.stdout.write(text)
        sys.stdout.flush()
        if "$ " in output_data.decode("utf-8", "replace"):
            prompt_found = True
            break
    else:
        if p.poll() is not None:
            break
        time.sleep(0.1)

if not prompt_found:
    print("ERROR: Shell prompt not reached within timeout.")
    sys.exit(1)

# Send pausetest command to xv6 shell
time.sleep(0.5)
try:
    p.stdin.write(b"pausetest\n")
    p.stdin.flush()
except Exception as e:
    print(f"Error sending pausetest command: {e}")
    sys.exit(1)

start_time = time.time()
passed = False

while time.time() - start_time < 90:
    try:
        chunk = os.read(p.stdout.fileno(), 4096)
    except (BlockingIOError, OSError):
        chunk = b""
    
    if chunk:
        output_data.extend(chunk)
        text = chunk.decode("utf-8", "replace")
        sys.stdout.write(text)
        sys.stdout.flush()
        if "=== ALL MODULE 1 TESTS PASSED ===" in output_data.decode("utf-8", "replace"):
            passed = True
            break
        if "ASSERTION FAILED" in output_data.decode("utf-8", "replace"):
            break
    else:
        if p.poll() is not None:
            break
        time.sleep(0.1)

# Send Ctrl-A X to cleanly terminate QEMU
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

if not passed:
    print("ERROR: Test suite did not reach completion within time limit.")
    sys.exit(1)
EOF
else
  # Fallback: pure shell with timeout
  (
    sleep 2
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
echo " TDD Assertion Verification Summary (TC-001 to TC-012)" | tee -a "${VERIFICATION_LOG}"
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
  "TC-012"
)

for tc in "${TCS[@]}"; do
  if grep -q "\[${tc}\] PASS:" "${VERIFICATION_LOG}"; then
    echo "  [PASS] ${tc}" | tee -a "${VERIFICATION_LOG}"
  else
    echo "  [FAIL] ${tc} assertion missing or failed" | tee -a "${VERIFICATION_LOG}"
    FAILED=1
  fi
done

echo "==========================================================" | tee -a "${VERIFICATION_LOG}"
if [ ${FAILED} -eq 0 ] && grep -q "=== ALL MODULE 1 TESTS PASSED ===" "${VERIFICATION_LOG}"; then
  echo ">>> OVERALL RESULT: ALL MODULE 1 TESTS PASSED (100% SUCCESS) <<<" | tee -a "${VERIFICATION_LOG}"
  exit 0
else
  echo ">>> OVERALL RESULT: ONE OR MORE TESTS FAILED <<<" | tee -a "${VERIFICATION_LOG}"
  exit 1
fi
