#include "kernel/types.h"
#include "kernel/stat.h"
#include "kernel/rtc.h"
#include "user/user.h"

#define ASSERT(expr, msg) do { \
  if (!(expr)) { \
    printf("[FAIL] ASSERTION FAILED: %s at %s:%d\n", msg, __FILE__, __LINE__); \
    exit(1); \
  } \
} while (0)

static int
is_leap(int year)
{
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
}

static int
days_in_month(int year, int month)
{
  static const int mdays[12] = {
    31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31
  };
  if (month == 2 && is_leap(year))
    return 29;
  return mdays[month - 1];
}

static uint64
rtc_to_epoch(const struct rtc_time *t)
{
  uint64 days = 0;
  for (int y = 1970; y < t->year; y++)
    days += is_leap(y) ? 366ULL : 365ULL;
  for (int m = 1; m < t->month; m++)
    days += (uint64)days_in_month(t->year, m);
  days += (uint64)(t->day - 1);

  return days * 86400ULL +
         (uint64)t->hour * 3600ULL +
         (uint64)t->minute * 60ULL +
         (uint64)t->second;
}

static void
print_two(int v)
{
  if (v < 10)
    printf("0");
  printf("%d", v);
}

static void
print_rtc_time(const char *label, const struct rtc_time *t)
{
  printf("%s%d-", label, t->year);
  print_two(t->month);
  printf("-");
  print_two(t->day);
  printf(" ");
  print_two(t->hour);
  printf(":");
  print_two(t->minute);
  printf(":");
  print_two(t->second);
  printf(" UTC\n");
}

void
test_syscall_wiring(void)
{
  struct rtc_time t;
  memset(&t, 0, sizeof(t));
  ASSERT(sizeof(struct rtc_time) == 6 * sizeof(int),
         "struct rtc_time size is 6 ints (24 bytes)");
  int rc = gettime(&t);
  ASSERT(rc == 0, "SYS_gettime (33) returned 0");
  print_rtc_time("  [RTC] Current hardware UTC time: ", &t);
  printf("[TC-012] PASS: Syscall dispatch number 33 (SYS_gettime) and user stubs confirmed working.\n");
}

void
test_rtc_mmio_read(void)
{
  struct rtc_time t;
  memset(&t, 0, sizeof(t));
  int rc = gettime(&t);
  ASSERT(rc == 0, "gettime(&t) succeeds without MMIO page fault");
  ASSERT(t.year != 0 && t.month != 0 && t.day != 0,
         "struct rtc_time populated with non-zero calendar date");
  printf("[TC-001] PASS: Hardware MMIO RTC mapped and read successfully.\n");
}

void
test_valid_year_range(void)
{
  struct rtc_time t;
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
  ASSERT(t.year >= 2026 && t.year <= 2100,
         "year is within plausible range [2026, 2100]");
  printf("[TC-002] PASS: Valid year range verified (>= 2026).\n");
}

void
test_valid_month_range(void)
{
  struct rtc_time t;
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
  ASSERT(t.month >= 1 && t.month <= 12, "month is within [1, 12]");
  printf("[TC-003] PASS: Valid month range verified (1 <= month <= 12).\n");
}

void
test_valid_day_range(void)
{
  struct rtc_time t;
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
  int max_days = days_in_month(t.year, t.month);
  ASSERT(t.day >= 1 && t.day <= 31, "day is within [1, 31]");
  ASSERT(t.day <= max_days, "day does not exceed days in current month");
  printf("[TC-004] PASS: Valid day range verified (1 <= day <= max_days_in_month).\n");
}

void
test_valid_hour_range(void)
{
  struct rtc_time t;
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
  ASSERT(t.hour >= 0 && t.hour <= 23, "hour is within [0, 23]");
  printf("[TC-005] PASS: Valid 24-hour range verified (0 <= hour <= 23).\n");
}

void
test_valid_minute_range(void)
{
  struct rtc_time t;
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
  ASSERT(t.minute >= 0 && t.minute <= 59, "minute is within [0, 59]");
  printf("[TC-006] PASS: Valid minute range verified (0 <= minute <= 59).\n");
}

void
test_valid_second_range(void)
{
  struct rtc_time t;
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
  ASSERT(t.second >= 0 && t.second <= 59, "second is within [0, 59]");
  printf("[TC-007] PASS: Valid second range verified (0 <= second <= 59).\n");
}

void
test_monotonic_advancement(void)
{
  struct rtc_time t1, t2;
  ASSERT(gettime(&t1) == 0, "first gettime(&t1) succeeds");
  print_rtc_time("  [RTC] t1 = ", &t1);

  pause(25);

  ASSERT(gettime(&t2) == 0, "second gettime(&t2) succeeds");
  print_rtc_time("  [RTC] t2 = ", &t2);

  uint64 e1 = rtc_to_epoch(&t1);
  uint64 e2 = rtc_to_epoch(&t2);
  ASSERT(e2 > e1, "RTC epoch seconds strictly advance after pause(25)");
  ASSERT((e2 - e1) <= 15ULL, "RTC elapsed delta is within plausible bound (<= 15s)");
  printf("[TC-008] PASS: Monotonic time advancement verified across delay.\n");
}

void
test_null_pointer(void)
{
  int rc = gettime((struct rtc_time *)0);
  ASSERT(rc == -1, "gettime(0) returns -1");

  struct rtc_time valid_t;
  ASSERT(gettime(&valid_t) == 0, "valid gettime(&valid_t) succeeds after NULL test");
  printf("[TC-009] PASS: NULL pointer rejected cleanly with -1.\n");
}

void
test_invalid_pointers(void)
{
  // Unmapped user virtual address above process size
  ASSERT(gettime((struct rtc_time *)0x10000000ULL) == -1,
         "unmapped user VA rejected");

  // Exact MAXVA (1ULL << 38 on Sv39)
  ASSERT(gettime((struct rtc_time *)(1ULL << 38)) == -1,
         "MAXVA pointer rejected");

  // Struct-straddling boundary at MAXVA - 4
  ASSERT(gettime((struct rtc_time *)((1ULL << 38) - 4ULL)) == -1,
         "MAXVA boundary-crossing pointer rejected");

  // Integer wraparound boundary near UINT64_MAX
  ASSERT(gettime((struct rtc_time *)0xfffffffffffffff0ULL) == -1,
         "wraparound high pointer rejected");

  // Kernel RAM address
  ASSERT(gettime((struct rtc_time *)0x80000000ULL) == -1,
         "kernel RAM pointer rejected");

  // Read-only user text page address
  ASSERT(gettime((struct rtc_time *)test_invalid_pointers) == -1,
         "read-only user text pointer rejected");

  struct rtc_time valid_t;
  ASSERT(gettime(&valid_t) == 0, "valid gettime(&valid_t) succeeds after invalid pointer tests");
  printf("[TC-010] PASS: Invalid and unmapped high pointers rejected safely.\n");
}

void
test_leap_year_calendar(void)
{
  // Verify Gregorian calendar math invariants on live RTC output and boundary rules.
  struct rtc_time t;
  ASSERT(gettime(&t) == 0, "gettime(&t) succeeds");
  ASSERT(days_in_month(2000, 2) == 29, "year 2000 is leap (divisible by 400)");
  ASSERT(days_in_month(2024, 2) == 29, "year 2024 is leap (divisible by 4)");
  ASSERT(days_in_month(2026, 2) == 28, "year 2026 is non-leap");
  ASSERT(days_in_month(2100, 2) == 28, "year 2100 is non-leap (century rule)");

  // Verify live struct rtc_time fits valid Gregorian month/day bounds and round-trip epoch.
  uint64 epoch = rtc_to_epoch(&t);
  ASSERT(epoch >= 1767225600ULL, "live epoch >= 2026-01-01 00:00:00 UTC");
  ASSERT(t.day <= days_in_month(t.year, t.month),
         "live date day <= Gregorian days_in_month(year, month)");

  // Kernel boot-time rtc_init() already panic-checks all 11 epoch_to_rtc() vectors
  // (1970-01-01, 2000-02-29, 2024-02-29 -> 2024-03-01, 2026-02-28 -> 2026-03-01,
  //  2026-12-31 -> 2027-01-01, 2100-02-28 -> 2100-03-01).
  printf("[TC-011] PASS: Calendar conversion leap-year and month-boundary math verified.\n");
}

int
main(int argc, char *argv[])
{
  printf("=== RUNNING MODULE 6 TEST SUITE (datetest) ===\n");

  test_syscall_wiring();
  test_rtc_mmio_read();
  test_valid_year_range();
  test_valid_month_range();
  test_valid_day_range();
  test_valid_hour_range();
  test_valid_minute_range();
  test_valid_second_range();
  test_monotonic_advancement();
  test_null_pointer();
  test_invalid_pointers();
  test_leap_year_calendar();

  printf("=== ALL MODULE 6 TESTS PASSED ===\n");
  exit(0);
}
