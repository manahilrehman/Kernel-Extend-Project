#!/usr/bin/env bash
# scripts/run_module05_tests.sh
# Automated Test Runner for Module 5: User IDs and File Permissions
# Compliant with AGENTS.md, docs/module-05/plan.md, and TC-001 through TC-021 specifications.

set -euo pipefail

MODULE_NAME="module-05"
LOG_DIR="logs/${MODULE_NAME}"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
VERIFICATION_LOG="${LOG_DIR}/verification.log"
TIMESTAMPED_LOG="${LOG_DIR}/permtest_${TIMESTAMP}.log"
TIMEOUT_SECONDS=180

mkdir -p "${LOG_DIR}"

echo "==========================================================" | tee "${VERIFICATION_LOG}"
echo " xv6-riscv Module 5: User IDs & File Permissions Test Runner" | tee -a "${VERIFICATION_LOG}"
echo " Timestamp: $(date)" | tee -a "${VERIFICATION_LOG}"
echo " Target Log: ${VERIFICATION_LOG}" | tee -a "${VERIFICATION_LOG}"
echo "==========================================================" | tee -a "${VERIFICATION_LOG}"

# Step 1: Clean and Build Target
echo "" | tee -a "${VERIFICATION_LOG}"
echo "[BUILD] Compiling kernel and file system image with permtest, dmesg, fdinfo, shmtest & pausetest..." | tee -a "${VERIFICATION_LOG}"

make -j"$(nproc 2>/dev/null || echo 2)" kernel/kernel fs.img 2>&1 | tee -a "${VERIFICATION_LOG}"

# Step 2: Execute QEMU with Watchdog Timeout
echo "" | tee -a "${VERIFICATION_LOG}"
echo "[EXEC] Booting xv6 in QEMU (timeout: ${TIMEOUT_SECONDS}s) and invoking tests..." | tee -a "${VERIFICATION_LOG}"

if command -v python3 >/dev/null 2>&1; then
  python3 - << 'EOF' 2>&1 | tee -a "${VERIFICATION_LOG}"
import subprocess, time, sys, os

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

# Step A: Run permtest (Module 5 verification)
time.sleep(0.5)
try:
    p.stdin.write(b"permtest\n")
    p.stdin.flush()
except Exception as e:
    print(f"Error sending permtest command: {e}")
    sys.exit(1)

perm_start = time.time()
perm_passed = False

while time.time() - perm_start < 60:
    try:
        chunk = os.read(p.stdout.fileno(), 4096)
    except (BlockingIOError, OSError):
        chunk = b""
    
    if chunk:
        output_data.extend(chunk)
        text = chunk.decode("utf-8", "replace")
        sys.stdout.write(text)
        sys.stdout.flush()
        if "=== ALL MODULE 5 TESTS PASSED ===" in output_data.decode("utf-8", "replace"):
            perm_passed = True
            break
        if "ASSERTION FAILED" in output_data.decode("utf-8", "replace"):
            break
    else:
        if p.poll() is not None:
            break
        time.sleep(0.1)

if not perm_passed:
    print("ERROR: permtest did not reach completion successfully.")

# Step B: Run dmesg (Module 4 non-regression)
time.sleep(0.5)
try:
    p.stdin.write(b"dmesg\n")
    p.stdin.flush()
except Exception as e:
    print(f"Error sending dmesg command: {e}")

dmesg_start = time.time()
dmesg_passed = False

while time.time() - dmesg_start < 60:
    try:
        chunk = os.read(p.stdout.fileno(), 4096)
    except (BlockingIOError, OSError):
        chunk = b""
    
    if chunk:
        output_data.extend(chunk)
        text = chunk.decode("utf-8", "replace")
        sys.stdout.write(text)
        sys.stdout.flush()
        if "=== ALL MODULE 4 TESTS PASSED ===" in output_data.decode("utf-8", "replace"):
            dmesg_passed = True
            break
        if "ASSERTION FAILED" in output_data.decode("utf-8", "replace"):
            break
    else:
        if p.poll() is not None:
            break
        time.sleep(0.1)

# Step C: Run fdinfo (Module 3 non-regression)
time.sleep(0.5)
try:
    p.stdin.write(b"fdinfo\n")
    p.stdin.flush()
except Exception as e:
    print(f"Error sending fdinfo command: {e}")

fd_start = time.time()
fd_passed = False

while time.time() - fd_start < 60:
    try:
        chunk = os.read(p.stdout.fileno(), 4096)
    except (BlockingIOError, OSError):
        chunk = b""
    
    if chunk:
        output_data.extend(chunk)
        text = chunk.decode("utf-8", "replace")
        sys.stdout.write(text)
        sys.stdout.flush()
        if "=== ALL MODULE 3 TESTS PASSED ===" in output_data.decode("utf-8", "replace"):
            fd_passed = True
            break
        if "ASSERTION FAILED" in output_data.decode("utf-8", "replace"):
            break
    else:
        if p.poll() is not None:
            break
        time.sleep(0.1)

# Step D: Run shmtest (Module 2 non-regression)
time.sleep(0.5)
try:
    p.stdin.write(b"shmtest\n")
    p.stdin.flush()
except Exception as e:
    print(f"Error sending shmtest command: {e}")

shm_start = time.time()
shm_passed = False

while time.time() - shm_start < 60:
    try:
        chunk = os.read(p.stdout.fileno(), 4096)
    except (BlockingIOError, OSError):
        chunk = b""
    
    if chunk:
        output_data.extend(chunk)
        text = chunk.decode("utf-8", "replace")
        sys.stdout.write(text)
        sys.stdout.flush()
        if "=== ALL MODULE 2 TESTS PASSED ===" in output_data.decode("utf-8", "replace"):
            shm_passed = True
            break
        if "ASSERTION FAILED" in output_data.decode("utf-8", "replace"):
            break
    else:
        if p.poll() is not None:
            break
        time.sleep(0.1)

# Step E: Run pausetest (Module 1 non-regression)
time.sleep(0.5)
try:
    p.stdin.write(b"pausetest\n")
    p.stdin.flush()
except Exception as e:
    print(f"Error sending pausetest command: {e}")

pause_start = time.time()
pause_passed = False

while time.time() - pause_start < 60:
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
            pause_passed = True
            break
        if "ASSERTION FAILED" in output_data.decode("utf-8", "replace"):
            break
    else:
        if p.poll() is not None:
            break
        time.sleep(0.1)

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

if not perm_passed:
    sys.exit(1)
EOF
else
  # Fallback: pure shell with timeout
  (
    sleep 2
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
echo " TDD Assertion Verification Summary (TC-001 to TC-021)" | tee -a "${VERIFICATION_LOG}"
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
  "TC-013"
  "TC-014"
  "TC-015"
  "TC-016"
  "TC-017"
)

for tc in "${TCS[@]}"; do
  if grep -q "\[${tc}\] PASS:" "${VERIFICATION_LOG}"; then
    echo "  [PASS] ${tc}" | tee -a "${VERIFICATION_LOG}"
  else
    echo "  [FAIL] ${tc} assertion missing or failed" | tee -a "${VERIFICATION_LOG}"
    FAILED=1
  fi
done

# TC-018: Non-Regression check for Module 4 (dmesg)
if grep -q "=== ALL MODULE 4 TESTS PASSED ===" "${VERIFICATION_LOG}"; then
  echo "  [PASS] TC-018: Module 4 (dmesg) non-regression confirmed (100% pass rate)." | tee -a "${VERIFICATION_LOG}"
else
  echo "  [FAIL] TC-018: Module 4 (dmesg) regression detected!" | tee -a "${VERIFICATION_LOG}"
  FAILED=1
fi

# TC-019: Non-Regression check for Module 3 (fdinfo)
if grep -q "=== ALL MODULE 3 TESTS PASSED ===" "${VERIFICATION_LOG}"; then
  echo "  [PASS] TC-019: Module 3 (fdinfo) non-regression confirmed (100% pass rate)." | tee -a "${VERIFICATION_LOG}"
else
  echo "  [FAIL] TC-019: Module 3 (fdinfo) regression detected!" | tee -a "${VERIFICATION_LOG}"
  FAILED=1
fi

# TC-020: Non-Regression check for Module 2 (shmtest)
if grep -q "=== ALL MODULE 2 TESTS PASSED ===" "${VERIFICATION_LOG}"; then
  echo "  [PASS] TC-020: Module 2 (shmtest) non-regression confirmed (100% pass rate)." | tee -a "${VERIFICATION_LOG}"
else
  echo "  [FAIL] TC-020: Module 2 (shmtest) regression detected!" | tee -a "${VERIFICATION_LOG}"
  FAILED=1
fi

# TC-021: Non-Regression check for Module 1 (pausetest)
if grep -q "=== ALL MODULE 1 TESTS PASSED ===" "${VERIFICATION_LOG}"; then
  echo "  [PASS] TC-021: Module 1 (pausetest) non-regression confirmed (100% pass rate)." | tee -a "${VERIFICATION_LOG}"
else
  echo "  [FAIL] TC-021: Module 1 (pausetest) regression detected!" | tee -a "${VERIFICATION_LOG}"
  FAILED=1
fi

echo "==========================================================" | tee -a "${VERIFICATION_LOG}"
if [ ${FAILED} -eq 0 ] && grep -q "=== ALL MODULE 5 TESTS PASSED ===" "${VERIFICATION_LOG}"; then
  echo ">>> OVERALL RESULT: ALL MODULE 5 TESTS PASSED (100% SUCCESS) <<<" | tee -a "${VERIFICATION_LOG}"
  exit 0
else
  echo ">>> OVERALL RESULT: ONE OR MORE TESTS FAILED <<<" | tee -a "${VERIFICATION_LOG}"
  exit 1
fi
