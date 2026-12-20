namespace io_zero_core;
import std;

fn overlaps(a0: i64, a1: i64, b0: i64, b1: i64) -> bool {
    return a0 < b1 && b0 < a1;
}

fn find_free_slot(active: bool[16]) -> i64 {
    for i in 16 {
        if !active[i] { return i; }
    }
    return -1;
}
