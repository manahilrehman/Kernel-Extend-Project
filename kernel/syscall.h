// System call numbers
#define SYS_fork   1
#define SYS_exit   2
#define SYS_wait   3
#define SYS_pipe   4
#define SYS_read   5
#define SYS_kill   6
#define SYS_exec   7
#define SYS_fstat  8
#define SYS_chdir  9
#define SYS_dup    10
#define SYS_getpid 11
#define SYS_sbrk   12
#define SYS_pause  13
#define SYS_uptime 14
#define SYS_open   15
#define SYS_write  16
#define SYS_mknod  17
#define SYS_unlink 18
#define SYS_link   19
#define SYS_mkdir  20
#define SYS_close  21
#define SYS_sync   22
/* MODULE 1: Process Pause/Resume */
#define SYS_pause_proc  23
#define SYS_resume_proc 24
/* MODULE 2: Shared Memory */
#define SYS_shmget      25
#define SYS_shmat       26
#define SYS_shmdt       27
/* MODULE 3: File Descriptor Info */
#define SYS_fdinfo      28
/* MODULE 4: Kernel Log Buffer (dmesg) */
#define SYS_klog        29
/* MODULE 5: User IDs and File Permissions */
#define SYS_setuid      30
#define SYS_getuid      31
#define SYS_chmod       32
/* MODULE 6: Real-Time Clock */
#define SYS_gettime     33
/* MODULE 7: Virtio Disk Statistics */
#define SYS_diskstat    34
/* MODULE 8: Lock Statistics */
#define SYS_lockstat    35
/* MODULE 9: CSR Dump */
#define SYS_csrdump     36
/* MODULE 10: TLB Flush Counter */
#define SYS_tlbstat     37
