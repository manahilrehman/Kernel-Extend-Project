#ifndef _DISKSTAT_H_
#define _DISKSTAT_H_

/* MODULE 7: Virtio Disk Statistics */
// Snapshot of Virtio block device I/O metrics
struct disk_stats {
  uint64 read_ops;        // Total completed block read requests
  uint64 write_ops;       // Total completed block write requests
  uint64 sectors_read;    // Cumulative 512-byte sectors read
  uint64 sectors_written; // Cumulative 512-byte sectors written
  uint64 bytes_read;      // Cumulative bytes read
  uint64 bytes_written;   // Cumulative bytes written
  uint64 io_errors;       // Cumulative Virtio device I/O errors
};

#endif // _DISKSTAT_H_
