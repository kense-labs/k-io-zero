namespace io_zero;
import std;
import .internal.io_zero_core;

struct Lease {
    id:      i64 = -1,
    start:   i64 = 0,
    end_pos: i64 = 0,
}

struct ZeroPool {
    capacity:     i64      = 64,
    starts:       i64[16]  = [0; 16],
    ends:         i64[16]  = [0; 16],
    active:       bool[16] = [false; 16],
    active_count: i64      = 0,
}

inline fn zero_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid borrow range"; }
    if rc == 2 { return "overlapping lease"; }
    return "lease table full";
}

inline fn lend_until(pool: ZeroPool&, start: i64, end_pos: i64, out: Lease&) -> i64 {
    out = Lease { .. };
    if pool.capacity < 1 || start < 0 || end_pos <= start || end_pos > pool.capacity {
        return 1;
    }
    for i in 16 {
        if pool.active[(i) & 15] {
            if io_zero_core::overlaps(start, end_pos, pool.starts[i], pool.ends[i]) {
                return 2;
            }
        }
    }
    let slot = io_zero_core::find_free_slot(pool.active);
    if slot < 0 { return 3; }
    pool.active[(slot) & 15] = true;
    pool.starts[(slot) & 15] = start;
    pool.ends[(slot) & 15] = end_pos;
    pool.active_count += 1;
    out = Lease { id: slot, start: start, end_pos: end_pos };
    return 0;
}

inline fn release_lease(pool: ZeroPool&, lease: Lease&) -> i64 {
    if lease.id < 0 || lease.id >= 16 || !pool.active[(lease.id) & 15] {
        return 1;
    }
    pool.active[(lease.id) & 15] = false;
    pool.starts[(lease.id) & 15] = 0;
    pool.ends[(lease.id) & 15] = 0;
    pool.active_count -= 1;
    lease.id = -1;
    return 0;
}
