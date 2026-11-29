#ifndef _KLOG_H_
#define _KLOG_H_

#define KLOG_SIZE 2048   // Capacity of kernel log ring buffer in bytes

void klog_init(void);
void klog_putc(char c);
int  klog_read(char *dst, int max_bytes);
int  klog_to_user(uint64 ubuf, int max_bytes);

#endif // _KLOG_H_
