import std;
import frontend_worker from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for term in 0..2 {
        for q in 0..3 {
            for sz_i in 0..4 {
                let sz = if sz_i == 0 { 0 } else if sz_i == 1 { 32 } else if sz_i == 2 { 1024 } else { 99999 };
                var w = frontend_worker::WorkerPort { terminated: term == 1, queued: q, max_queue: 2, seq: 0 };
                let exp = term == 0 && sz > 0 && sz <= 65536 && q < 2;
                let r = frontend_worker::post_message(w, sz);
                let post = if exp {
                    r.rc == 0 && r.msg_seq == 1 && w.queued == q + 1
                } else {
                    r.rc > 0 && r.msg_seq == 0 && w.queued == q
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
