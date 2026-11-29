#ifndef _FDINFO_H_
#define _FDINFO_H_

// Underlying file types
#define FD_TYPE_NONE    0   // Closed or unused descriptor
#define FD_TYPE_PIPE    1   // UNIX Pipe
#define FD_TYPE_INODE   2   // Regular file or directory
#define FD_TYPE_DEVICE  3   // Device file (e.g. CONSOLE)

// Diagnostic metadata container
struct fd_info {
  int type;          // FD_TYPE_* enum value
  int ref;           // Reference count in ftable
  int readable;      // 1 if opened with read permission, 0 otherwise
  int writable;      // 1 if opened with write permission, 0 otherwise
  uint offset;       // Current read/write file offset (bytes)
  uint size;         // File size in bytes (FD_TYPE_INODE)
  uint inum;         // Inode number (FD_TYPE_INODE or FD_TYPE_DEVICE)
  short major;       // Major device number (FD_TYPE_DEVICE)
  short minor;       // Minor device number (FD_TYPE_DEVICE)
};

#endif // _FDINFO_H_
