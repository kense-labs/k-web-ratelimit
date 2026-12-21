namespace web_ratelimit_core;
import std;

inline fn ceil_div(num: i64, den: i64) -> i64 {
    return (num + den - 1) / den;
}

inline fn refill_amount(elapsed: i64, rate: i64, cap: i64, cur: i64) -> i64 {
    if elapsed <= 0 { return cur; }
    var gain = elapsed * rate;
    if gain > cap { gain = cap; }
    var next = cur + gain;
    if next > cap { next = cap; }
    return next;
}
