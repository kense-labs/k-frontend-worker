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
    print("E2E OK");
}
