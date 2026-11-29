#define T_DIR    1 // Directory
#define T_FILE   2 // File
#define T_DEVICE 3 // Device

// Permission Mode Bitmasks (Module 5)
#ifndef S_IRWXU
#define S_IRWXU 0700 // Owner read, write, execute
#define S_IRUSR 0400 // Owner read
#define S_IWUSR 0200 // Owner write
#define S_IXUSR 0100 // Owner execute

#define S_IRWXG 0070 // Group read, write, execute
#define S_IRGRP 0040 // Group read
#define S_IWGRP 0020 // Group write
#define S_IXGRP 0010 // Group execute

#define S_IRWXO 0007 // Others read, write, execute
#define S_IROTH 0004 // Others read
#define S_IWOTH 0002 // Others write
#define S_IXOTH 0001 // Others execute
#endif

#define PERM_READ  04
#define PERM_WRITE 02
#define PERM_EXEC  01

struct stat {
  int dev;     // File system's disk device
  uint ino;    // Inode number
  short type;  // Type of file
  short nlink; // Number of links to file
  uint64 size; // Size of file in bytes
};
