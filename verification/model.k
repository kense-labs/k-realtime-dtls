import std;
import realtime_dtls from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let cts = [22, 23, 99];
    let payloads = ["", "0123456789abcdef", "0123456789abcdefX"];
    for ci in 3 {
        for pi in 3 {
            for ep in 2 {
                var s = realtime_dtls::new_session(1, 16);
                let r = realtime_dtls::protect_datagram(s, cts[ci], ep, payloads[pi]);
                let exp = ci < 2 && ep == 1 && payloads[pi].len <= 16;
                let post = if exp {
                    r.rc == 0 && r.record_bytes == 21 + payloads[pi].len && s.next_seq == 1
                } else {
                    r.rc != 0 && s.next_seq == 0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
