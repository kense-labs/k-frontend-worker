namespace frontend_worker_core;

fn valid_payload(bytes: i64) -> bool { return bytes > 0 && bytes <= 65536; }
