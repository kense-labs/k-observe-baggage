namespace observe_baggage_core;

import std;

inline fn valid_token(s: const u8[:]) -> bool {
    if s.len == 0 || s.len > 32 { return false; }
    for i in 0..s.len {
        let b = s[i];
        let ok = (b >= 97 && b <= 122) || (b >= 65 && b <= 90) || (b >= 48 && b <= 57) || b == 45 || b == 95 || b == 46;
        if !ok { return false; }
    }
    return true;
}
