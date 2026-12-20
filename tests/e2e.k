import std;
import realtime_dtls from "..";

fn main() {
    // 01: protect application data (23) datagrams advancing sequence
    var s = realtime_dtls::new_session(1, 32);
    let r1 = realtime_dtls::protect_datagram(s, 23, 1, "hello");
    assert(r1.ok && r1.seq == 0 && r1.record_bytes == 26 && r1.mac_tag != 0);
    let r2 = realtime_dtls::protect_datagram(s, 23, 1, "hello");
    assert(r2.ok && r2.seq == 1 && r2.mac_tag != r1.mac_tag);

    // 02: diagnostics for bad content type, epoch mismatch, MTU exceeded
    let e1 = realtime_dtls::protect_datagram(s, 99, 1, "hi");
    assert(!e1.ok && e1.rc == 1 && realtime_dtls::dtls_diagnostic(e1.rc) == "invalid_dtls_content_type");
    let e2 = realtime_dtls::protect_datagram(s, 23, 0, "hi");
    assert(!e2.ok && e2.rc == 2 && realtime_dtls::dtls_diagnostic(e2.rc) == "dtls_epoch_mismatch");
    let e3 = realtime_dtls::protect_datagram(s, 23, 1, "012345678901234567890123456789012");
    assert(!e3.ok && e3.rc == 3 && realtime_dtls::dtls_diagnostic(e3.rc) == "datagram_exceeds_mtu");
    assert(s.next_seq == 2);

    // 03: exact MTU=16 boundary succeeds
    var s2 = realtime_dtls::new_session(2, 16);
    let r3 = realtime_dtls::protect_datagram(s2, 22, 2, "0123456789abcdef");
    assert(r3.ok && r3.record_bytes == 37);
    // diagnostic coverage
    assert(realtime_dtls::dtls_diagnostic(0) == "ok");
    assert(realtime_dtls::dtls_diagnostic(1) == "invalid_dtls_content_type");
    assert(realtime_dtls::dtls_diagnostic(2) == "dtls_epoch_mismatch");
    assert(realtime_dtls::dtls_diagnostic(3) == "datagram_exceeds_mtu");
    assert(realtime_dtls::dtls_diagnostic(99) == "unknown_dtls_error");
    assert(realtime_dtls::dtls_diagnostic(-1) == "unknown_dtls_error");
    print("E2E OK");
}
