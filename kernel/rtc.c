/* MODULE 6: Real-Time Clock */
#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "memlayout.h"
#include "spinlock.h"
#include "rtc.h"

static struct spinlock rtc_lock;

static int
is_leap_year(int year)
{
  return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
}

static int
month_days(int year, int month_idx)
{
  static const int mdays[12] = {
    31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31
  };
  if (month_idx == 1 && is_leap_year(year))
    return 29;
  return mdays[month_idx];
}

// Convert Unix epoch seconds (since 1970-01-01 00:00:00 UTC) into struct rtc_time.
void
epoch_to_rtc(uint64 epoch_sec, struct rtc_time *t)
{
  uint64 total_minutes = epoch_sec / 60ULL;
  t->second = (int)(epoch_sec % 60ULL);

  uint64 total_hours = total_minutes / 60ULL;
  t->minute = (int)(total_minutes % 60ULL);

  uint64 days = total_hours / 24ULL;
  t->hour = (int)(total_hours % 24ULL);

  int year = 1970;
  for (;;) {
    uint64 ydays = is_leap_year(year) ? 366ULL : 365ULL;
    if (days < ydays)
      break;
    days -= ydays;
    year++;
  }
  t->year = year;

  int mon = 0;
  while (mon < 11) {
    uint64 md = (uint64)month_days(year, mon);
    if (days < md)
      break;
    days -= md;
    mon++;
  }
  t->month = mon + 1;
  t->day = (int)days + 1;
}

static void
rtc_verify_calendar_vectors(void)
{
  static const struct {
    uint64 epoch;
    int year;
    int month;
    int day;
    int hour;
    int minute;
    int second;
  } vectors[] = {
    {0ULL,          1970,  1,  1,  0,  0,  0},
    {951782400ULL,  2000,  2, 29,  0,  0,  0},
    {1709164800ULL, 2024,  2, 29,  0,  0,  0},
    {1709251199ULL, 2024,  2, 29, 23, 59, 59},
    {1709251200ULL, 2024,  3,  1,  0,  0,  0},
    {1772236800ULL, 2026,  2, 28,  0,  0,  0},
    {1772323200ULL, 2026,  3,  1,  0,  0,  0},
    {1798761599ULL, 2026, 12, 31, 23, 59, 59},
    {1798761600ULL, 2027,  1,  1,  0,  0,  0},
    {4107456000ULL, 2100,  2, 28,  0,  0,  0},
    {4107542400ULL, 2100,  3,  1,  0,  0,  0},
  };

  struct rtc_time out;
  for (int i = 0; i < (int)(sizeof(vectors) / sizeof(vectors[0])); i++) {
    epoch_to_rtc(vectors[i].epoch, &out);
    if (out.year != vectors[i].year || out.month != vectors[i].month ||
        out.day != vectors[i].day || out.hour != vectors[i].hour ||
        out.minute != vectors[i].minute || out.second != vectors[i].second) {
      panic("rtc_verify_calendar_vectors");
    }
  }
}

void
rtc_init(void)
{
  initlock(&rtc_lock, "rtc");
  rtc_verify_calendar_vectors();
}

int
rtc_get_time(struct rtc_time *t)
{
  if (t == 0)
    return -1;

  acquire(&rtc_lock);

  volatile uint32 *base = (volatile uint32 *)RTC_MMIO_BASE;
  // Reading RTC_TIME_LOW (0x00) latches upper 32 bits into RTC_TIME_HIGH (0x04).
  uint32 low = base[0];
  __sync_synchronize();
  uint32 high = base[1];

  release(&rtc_lock);

  uint64 time_ns = ((uint64)high << 32) | (uint64)low;
  uint64 epoch_sec = time_ns / 1000000000ULL;

  epoch_to_rtc(epoch_sec, t);
  return 0;
}
