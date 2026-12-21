namespace realtime_dtls_core;
import std;

inline fn valid_content_type(ct: i64) -> bool {
    return ct == 20 || ct == 21 || ct == 22 || ct == 23;
}

inline fn tag64(epoch: i64, seq: i64, payload: const u8[:]) -> u64 {
    var h: u64 = 1469598103934665603;
    h = (h ^ (epoch as u64)) * 1099511628211;
    h = (h ^ (seq as u64)) * 1099511628211;
    for i in payload.len { h = (h ^ (payload[i] as u64)) * 1099511628211; }
    return h;
}
