import std;
import web_ratelimit from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for init_tok in 5 {
        for elapsed in 3 {
            for cost in 1..6 {
                var b = web_ratelimit::new_bucket(4, 1, 10);
                b.tokens = init_tok;
                if b.tokens > 4 { b.tokens = 4; }
                let cur_after_refill = if b.tokens + elapsed > 4 { 4 } else { b.tokens + elapsed };
                let r = web_ratelimit::allow_request(b, 10 + elapsed, cost);
                let exp = cost <= 4 && cur_after_refill >= cost;
                let post = if exp {
                    r.rc == 0 && r.remaining == cur_after_refill - cost && r.retry_after_sec == 0
                } else if cost > 4 {
                    r.rc == 1
                } else {
                    r.rc == 3 && r.retry_after_sec == cost - cur_after_refill && b.tokens == cur_after_refill
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
