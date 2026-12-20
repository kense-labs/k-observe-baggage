namespace observe_baggage;

import std;
import .internal.observe_baggage_core;

struct Baggage {
    max_items:   i64         = 8,
    max_bytes:   i64         = 64,
    count:       i64         = 0,
    total_bytes: i64         = 0,
    keys:        u8[..31][8] = [""; 8],
    vals:        u8[..31][8] = [""; 8],
}

struct AttachResult {
    ok:          bool = false,
    rc:          i64  = 0,
    count_after: i64  = 0,
    bytes_after: i64  = 0,
}

fn baggage_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_baggage_token"; }
    if rc == 2 { return "baggage_item_limit"; }
    if rc == 3 { return "baggage_byte_budget_exceeded"; }
    return "unknown_error";
}

fn attach_baggage(bg: Baggage&, key: const u8[:], val: const u8[:]) -> AttachResult {
    if !observe_baggage_core::valid_token(key) || !observe_baggage_core::valid_token(val) {
        return AttachResult { ok: false, rc: 1, count_after: bg.count, bytes_after: bg.total_bytes };
    }
    var pos: i64 = -1;
    for i in 0..bg.count {
        if bg.keys[i][..] == key { pos = i; break; }
    }
    let entry_bytes = key.len + 1 + val.len;
    let delta = if pos >= 0 { entry_bytes - (bg.keys[pos].len + 1 + bg.vals[pos].len) } else { entry_bytes };
    if pos < 0 && bg.count >= bg.max_items {
        return AttachResult { ok: false, rc: 2, count_after: bg.count, bytes_after: bg.total_bytes };
    }
    if bg.total_bytes + delta > bg.max_bytes {
        return AttachResult { ok: false, rc: 3, count_after: bg.count, bytes_after: bg.total_bytes };
    }
    if pos >= 0 {
        bg.vals[pos] = val;
    } else {
        bg.keys[bg.count] = key;
        bg.vals[bg.count] = val;
        bg.count += 1;
    }
    bg.total_bytes += delta;
    return AttachResult { ok: true, rc: 0, count_after: bg.count, bytes_after: bg.total_bytes };
}
