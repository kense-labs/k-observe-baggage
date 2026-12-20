import std;
import observe_baggage from "..";

fn main() {
    var bg = observe_baggage::Baggage { max_items: 4, max_bytes: 20, .. };
    let r1 = observe_baggage::attach_baggage(bg, "tenant", "t1"); // 6+1+2=9
    assert(r1.ok && r1.count_after == 1 && r1.bytes_after == 9);
    let r2 = observe_baggage::attach_baggage(bg, "env", "prod"); // 3+1+4=8 -> 17
    assert(r2.ok && r2.count_after == 2 && r2.bytes_after == 17);

    let e = observe_baggage::attach_baggage(bg, "region", "us"); // 6+1+2=9 -> 26 > 20
    assert(!e.ok && e.rc == 3 && bg.count == 2);
    assert(observe_baggage::baggage_diagnostic(e.rc) == "baggage_byte_budget_exceeded");
    assert(observe_baggage::baggage_diagnostic(99) == "unknown_error");
    let e1 = observe_baggage::attach_baggage(bg, "", "v");
    assert(!e1.ok && e1.rc == 1);
    let ru = observe_baggage::attach_baggage(bg, "tenant", "t2");
    assert(ru.ok && ru.count_after == 2 && ru.bytes_after == 17);
    var bg2 = observe_baggage::Baggage { max_items: 1, max_bytes: 64, .. };
    assert(observe_baggage::attach_baggage(bg2, "a", "1").ok);
    let e2 = observe_baggage::attach_baggage(bg2, "b", "2");
    assert(!e2.ok && e2.rc == 2);
    print("E2E OK");
}
