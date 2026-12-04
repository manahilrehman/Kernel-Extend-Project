#define SBRK_ERROR ((char *)-1)

struct stat;

// system calls
int fork(void);
int exit(int) __attribute__((noreturn));
int wait(int *);
int pipe(int *);
int write(int, const void *, int);
int read(int, void *, int);
int close(int);
int kill(int);
int exec(const char *, char **);
int open(const char *, int);
int mknod(const char *, short, short);
int unlink(const char *);
int fstat(int fd, struct stat *);
int link(const char *, const char *);
int mkdir(const char *);
int chdir(const char *);
int dup(int);
int getpid(void);
char *sys_sbrk(int, int);
int pause(int);
int uptime(void);
int sync(void);
/* MODULE 1: Process Pause/Resume */
int pause_proc(int);
int resume_proc(int);
/* MODULE 2: Shared Memory */
int shmget(int, int);
void *shmat(int);
int shmdt(const void *);
/* MODULE 3: File Descriptor Info */
struct fd_info;
int fdinfo(int, struct fd_info *);
/* MODULE 4: Kernel Log Buffer (dmesg) */
int klog(char *, int);
/* MODULE 5: User IDs and File Permissions */
int setuid(int);
int getuid(void);
int chmod(const char *, int);
/* MODULE 6: Real-Time Clock */
struct rtc_time;
int gettime(struct rtc_time *);
/* MODULE 7: Virtio Disk Statistics */
struct disk_stats;
int diskstat(struct disk_stats *);
/* MODULE 8: Lock Statistics */
struct lock_stat;
int lockstat(struct lock_stat *, int);
/* MODULE 9: CSR Dump */
struct csr_dump;
int csrdump(struct csr_dump *);
/* MODULE 10: TLB Flush Counter */
struct tlb_stats;
int tlbstat(struct tlb_stats *);

// ulib.c
int stat(const char *, struct stat *);
char *strcpy(char *, const char *);
void *memmove(void *, const void *, int);
char *strchr(const char *, char c);
int strcmp(const char *, const char *);
char *gets(char *, int max);
uint strlen(const char *);
void *memset(void *, int, uint);
int atoi(const char *);
int memcmp(const void *, const void *, uint);
void *memcpy(void *, const void *, uint);
char *sbrk(int);
char *sbrklazy(int);

// printf.c
void fprintf(int, const char *, ...) __attribute__((format(printf, 2, 3)));
void printf(const char *, ...) __attribute__((format(printf, 1, 2)));

// umalloc.c
void *malloc(uint);
void free(void *);
