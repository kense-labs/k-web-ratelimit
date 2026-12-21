namespace web_ratelimit;
import std;
import .internal.web_ratelimit_core;

struct TokenBucket {
    capacity:       i64 = 10,
    refill_per_sec: i64 = 2,
    tokens:         i64 = 10,
    last_sec:       i64 = 0,
}

struct RateResult {
    ok:              bool = false,
    rc:              i64  = 0,
    remaining:       i64  = 0,
    retry_after_sec: i64  = 0,
}

inline fn new_bucket(capacity: i64, refill_per_sec: i64, start_sec: i64) -> TokenBucket {
    var cap = capacity;
    if cap < 1 { cap = 1; }
    var rate = refill_per_sec;
    if rate < 1 { rate = 1; }
    return TokenBucket { capacity: cap, refill_per_sec: rate, tokens: cap, last_sec: start_sec };
}

inline fn ratelimit_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_request_cost"; }
    if rc == 2 { return "clock_regression_rejected"; }
    if rc == 3 { return "rate_limit_exceeded"; }
    return "unknown_ratelimit_error";
}

inline fn allow_request(bucket: TokenBucket&, now_sec: i64, cost: i64) -> RateResult {
    if cost <= 0 || cost > bucket.capacity {
        return RateResult { ok: false, rc: 1, remaining: bucket.tokens, retry_after_sec: 0 };
    }
    if now_sec < bucket.last_sec {
        return RateResult { ok: false, rc: 2, remaining: bucket.tokens, retry_after_sec: 0 };
    }
    let elapsed = now_sec - bucket.last_sec;
    bucket.tokens = web_ratelimit_core::refill_amount(elapsed, bucket.refill_per_sec, bucket.capacity, bucket.tokens);
    bucket.last_sec = now_sec;

    if bucket.tokens < cost {
        let deficit = cost - bucket.tokens;
        let wait = web_ratelimit_core::ceil_div(deficit, bucket.refill_per_sec);
        return RateResult { ok: false, rc: 3, remaining: bucket.tokens, retry_after_sec: wait };
    }
    bucket.tokens -= cost;
    return RateResult { ok: true, rc: 0, remaining: bucket.tokens, retry_after_sec: 0 };
}
