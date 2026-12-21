namespace frontend_worker;

import std;
import .internal.frontend_worker_core;

struct WorkerPort {
    terminated: bool = false,
    queued:     i64  = 0,
    max_queue:  i64  = 4,
    seq:        i64  = 0,
}

struct PostResult {
    ok:      bool = false,
    rc:      i64  = 0,
    msg_seq: i64  = 0,
    queued:  i64  = 0,
}

inline fn worker_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "worker_terminated"; }
    if rc == 2 { return "invalid_message_payload"; }
    if rc == 3 { return "worker_inbox_full"; }
    return "unknown_error";
}

inline fn post_message(w: WorkerPort&, payload_bytes: i64) -> PostResult {
    if w.terminated {
        return PostResult { ok: false, rc: 1, queued: w.queued, .. };
    }
    if !frontend_worker_core::valid_payload(payload_bytes) {
        return PostResult { ok: false, rc: 2, queued: w.queued, .. };
    }
    if w.queued >= w.max_queue {
        return PostResult { ok: false, rc: 3, queued: w.queued, .. };
    }
    w.seq += 1;
    w.queued += 1;
    return PostResult { ok: true, rc: 0, msg_seq: w.seq, queued: w.queued };
}
