namespace frontend_worker_core;

inline fn valid_payload(bytes: i64) -> bool { return bytes > 0 && bytes <= 65536; }
