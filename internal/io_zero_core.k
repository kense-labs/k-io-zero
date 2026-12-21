namespace io_zero_core;
import std;

inline fn overlaps(a0: i64, a1: i64, b0: i64, b1: i64) -> bool {
    return a0 < b1 && b0 < a1;
}

inline fn find_free_slot(active: const bool[16]&) -> i64 {
    for i in 16 {
        if !active[i] { return i; }
    }
    return -1;
}
