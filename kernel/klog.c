#include "types.h"
#include "riscv.h"
#include "defs.h"
#include "param.h"
#include "spinlock.h"
#include "proc.h"
#include "klog.h"

/* MODULE 4: Kernel Log Buffer (dmesg) Implementation */

struct {
  struct spinlock lock;
  char buf[KLOG_SIZE];
  uint head; // Monotonically increasing write sequence counter
} klog_buf;

static struct spinlock klog_copy_lock;
static char klog_copy_buf[KLOG_SIZE];

extern volatile int panicking;

void
klog_init(void)
{
  initlock(&klog_buf.lock, "klog");
  initlock(&klog_copy_lock, "klog_copy");
  klog_buf.head = 0;
  for (int i = 0; i < KLOG_SIZE; i++)
    klog_buf.buf[i] = 0;
}

void
klog_putc(char c)
{
  int need_lock = (panicking == 0);

  if (need_lock)
    acquire(&klog_buf.lock);

  klog_buf.buf[klog_buf.head % KLOG_SIZE] = c;
  klog_buf.head++;

  if (need_lock)
    release(&klog_buf.lock);
}

int
klog_read(char *dst, int max_bytes)
{
  if (dst == 0 || max_bytes <= 0)
    return -1;

  acquire(&klog_buf.lock);

  uint total = klog_buf.head;
  uint available = (total < KLOG_SIZE) ? total : KLOG_SIZE;

  if (available == 0) {
    release(&klog_buf.lock);
    return 0;
  }

  uint n = (available < (uint)max_bytes) ? available : (uint)max_bytes;
  uint start = total - n;

  for (uint i = 0; i < n; i++) {
    dst[i] = klog_buf.buf[(start + i) % KLOG_SIZE];
  }

  release(&klog_buf.lock);
  return n;
}

int
klog_to_user(uint64 ubuf, int max_bytes)
{
  if (ubuf == 0 || ubuf >= MAXVA || max_bytes <= 0)
    return -1;

  int req = (max_bytes < KLOG_SIZE) ? max_bytes : KLOG_SIZE;

  acquire(&klog_copy_lock);
  int n = klog_read(klog_copy_buf, req);
  if (n < 0) {
    release(&klog_copy_lock);
    return -1;
  }

  if (n > 0) {
    if (either_copyout(1, ubuf, klog_copy_buf, n) < 0) {
      release(&klog_copy_lock);
      return -1;
    }
  }

  release(&klog_copy_lock);
  return n;
}
