#ifndef _RTC_H_
#define _RTC_H_

/* MODULE 6: Real-Time Clock */
// Structured date and time representation (UTC)
struct rtc_time {
  int year;   // e.g. 2026
  int month;  // 1 - 12
  int day;    // 1 - 31
  int hour;   // 0 - 23 (24-hour UTC format)
  int minute; // 0 - 59
  int second; // 0 - 59
};

#endif // _RTC_H_
