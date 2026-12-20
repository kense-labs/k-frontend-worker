import std;
import frontend_worker from "..";

fn main() {
    var w = frontend_worker::WorkerPort { terminated: false, queued: 0, max_queue: 2, seq: 0 };
    let r = frontend_worker::post_message(w, 128);
    assert(r.ok && r.msg_seq == 1 && w.queued == 1);

    w.terminated = true;
    let t = frontend_worker::post_message(w, 64);
    assert(!t.ok && t.rc == 1 && w.queued == 1);
    assert(frontend_worker::worker_diagnostic(t.rc) == "worker_terminated");
    assert(frontend_worker::worker_diagnostic(0) == "ok");
    assert(frontend_worker::worker_diagnostic(1) == "worker_terminated");
    assert(frontend_worker::worker_diagnostic(2) == "invalid_message_payload");
    assert(frontend_worker::worker_diagnostic(3) == "worker_inbox_full");
    assert(frontend_worker::worker_diagnostic(99) == "unknown_error");
    var cov_w = frontend_worker::WorkerPort { terminated: false, queued: 0, max_queue: 1, seq: 0 };
    let cov_badp = frontend_worker::post_message(cov_w, 0);
    assert(!cov_badp.ok && cov_badp.rc == 2);
    let cov_ok1 = frontend_worker::post_message(cov_w, 64);
    assert(cov_ok1.ok);
    let cov_full = frontend_worker::post_message(cov_w, 64);
    assert(!cov_full.ok && cov_full.rc == 3);
    print("E2E OK");
}
