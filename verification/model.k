import std;
import observe_baggage from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for cur in 0..3 {
        for mb in 0..3 {
            let max_b = if mb == 0 { 8 } else if mb == 1 { 12 } else { 20 };
            for ki in 0..4 {
                var bg = observe_baggage::Baggage { max_items: 2, max_bytes: max_b, count: cur, total_bytes: cur * 5, .. };
                if cur >= 1 { bg.keys[0] = "k1"; bg.vals[0] = "v1"; } // len=5
                if cur >= 2 { bg.keys[1] = "k2"; bg.vals[1] = "v2"; } // len=5
                let k = if ki == 0 { "k3" } else if ki == 1 { "k1" } else if ki == 2 { "bad=k" } else { "longkey" };
                let v = "val";
                let valid = ki != 2;
                let is_upd = ki == 1 && cur >= 1;
                let entry_b = k.len + 1 + 3;
                let delta = if is_upd { entry_b - 5 } else { entry_b };
                let exp = valid && (is_upd || cur < 2) && (cur * 5 + delta <= max_b);
                let r = observe_baggage::attach_baggage(bg, k, v);
                let want_cnt = if !exp { cur } else if is_upd { cur } else { cur + 1 };
                let post = if exp {
                    r.rc == 0 && r.count_after == want_cnt && r.bytes_after == cur * 5 + delta && bg.total_bytes <= max_b
                } else {
                    r.rc > 0 && bg.count == cur && bg.total_bytes == cur * 5
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
