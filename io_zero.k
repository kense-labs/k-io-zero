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
    var slot: i64 = -1;
    for i in 16 {
        if pool.active[i] {
            if io_zero_core::overlaps(start, end_pos, pool.starts[i], pool.ends[i]) {
                return 2;
            }
        } else if slot < 0 {
            slot = i;
        }
    }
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

inline fn is_leased(pool: const ZeroPool&, start: i64, end_pos: i64) -> bool {
    if start < 0 || end_pos <= start { return false; }
    for i in 16 {
        if pool.active[i] && io_zero_core::overlaps(start, end_pos, pool.starts[i], pool.ends[i]) {
            return true;
        }
    }
    return false;
}

inline fn leased_bytes(pool: const ZeroPool&) -> i64 {
    var total: i64 = 0;
    for i in 16 {
        if pool.active[i] {
            total += pool.ends[i] - pool.starts[i];
        }
    }
    return total;
}

inline fn free_bytes(pool: const ZeroPool&) -> i64 {
    if pool.capacity < 0 { return 0; }
    let used = leased_bytes(pool);
    return if used < pool.capacity { pool.capacity - used } else { 0 };
}

inline fn lease_slice(buf: const u8[:], lease: Lease) -> const u8[:] {
    if lease.id < 0 || lease.start < 0 || lease.end_pos < lease.start || lease.end_pos > buf.len {
        return "";
    }
    return buf[lease.start..lease.end_pos];
}

inline fn release_all(pool: ZeroPool&) -> i64 {
    let n = pool.active_count;
    for i in 16 {
        pool.active[i] = false;
        pool.starts[i] = 0;
        pool.ends[i] = 0;
    }
    pool.active_count = 0;
    return n;
}
