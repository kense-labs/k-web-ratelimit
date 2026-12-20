import std;
import web_ratelimit from "..";

fn main() {
    // 01: burst drain, rate-limit rejection with retry_after, then refill recovery
    var b = web_ratelimit::new_bucket(5, 2, 100);
    let r1 = web_ratelimit::allow_request(b, 100, 3);
    assert(r1.ok && r1.remaining == 2);
    let r2 = web_ratelimit::allow_request(b, 100, 2);
    assert(r2.ok && r2.remaining == 0);
    let e1 = web_ratelimit::allow_request(b, 100, 3);
    assert(!e1.ok && e1.rc == 3 && e1.retry_after_sec == 2 && web_ratelimit::ratelimit_diagnostic(e1.rc) == "rate_limit_exceeded");
    let r3 = web_ratelimit::allow_request(b, 102, 3);
    assert(r3.ok && r3.remaining == 1);

    // 02: diagnostics for invalid cost and clock regression
    let e2 = web_ratelimit::allow_request(b, 102, 6);
    assert(!e2.ok && e2.rc == 1 && web_ratelimit::ratelimit_diagnostic(e2.rc) == "invalid_request_cost");
    let e3 = web_ratelimit::allow_request(b, 101, 1);
    assert(!e3.ok && e3.rc == 2 && web_ratelimit::ratelimit_diagnostic(e3.rc) == "clock_regression_rejected");

    // 03: isolated replay
    var b2 = web_ratelimit::new_bucket(4, 1, 0);
    assert(web_ratelimit::allow_request(b2, 10, 4).ok && b2.tokens == 0);
    print("E2E OK");
}
