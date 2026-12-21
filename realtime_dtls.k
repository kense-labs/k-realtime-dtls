namespace realtime_dtls;
import std;
import .internal.realtime_dtls_core;

struct DtlsSession {
    epoch:    i64 = 1,
    next_seq: i64 = 0,
    max_mtu:  i64 = 1200,
}

struct ProtectResult {
    ok:           bool = false,
    rc:           i64  = 0,
    seq:          i64  = 0,
    record_bytes: i64  = 0,
    mac_tag:      u64  = 0,
}

inline fn new_session(epoch: i64, max_mtu: i64) -> DtlsSession {
    var m = if max_mtu < 16 { 16 } else { max_mtu };
    return DtlsSession { epoch: epoch, next_seq: 0, max_mtu: m };
}

inline fn dtls_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_dtls_content_type"; }
    if rc == 2 { return "dtls_epoch_mismatch"; }
    if rc == 3 { return "datagram_exceeds_mtu"; }
    return "unknown_dtls_error";
}

inline fn protect_datagram(
    st:           DtlsSession&,
    content_type: i64,
    epoch:        i64,
    payload:      const u8[:],
) -> ProtectResult {
    if !realtime_dtls_core::valid_content_type(content_type) {
        return ProtectResult { ok: false, rc: 1, .. };
    }
    if epoch != st.epoch {
        return ProtectResult { ok: false, rc: 2, .. };
    }
    if payload.len > st.max_mtu {
        return ProtectResult { ok: false, rc: 3, .. };
    }
    let seq = st.next_seq;
    st.next_seq += 1;
    let tag = realtime_dtls_core::tag64(epoch, seq, payload);
    // 13-byte DTLS 1.2 record header + payload + 8-byte MAC tag
    return ProtectResult { ok: true, rc: 0, seq: seq, record_bytes: 13 + payload.len + 8, mac_tag: tag };
}
