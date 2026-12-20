import std;
import io_zero from "..";

fn main() {
    var pool = io_zero::ZeroPool { capacity: 16, .. };
    var l1 = io_zero::Lease { .. };
    var l2 = io_zero::Lease { .. };
    var l3 = io_zero::Lease { .. };
    // 01: disjoint adjacent leases succeed
    assert(io_zero::lend_until(pool, 0, 6, l1) == 0 && l1.id == 0);
    assert(io_zero::lend_until(pool, 6, 12, l2) == 0 && l2.id == 1 && pool.active_count == 2);

    // 02: partial overlap rejected
    let rc_ov = io_zero::lend_until(pool, 4, 8, l3);
    assert(rc_ov == 2 && l3.id == -1 && io_zero::zero_diagnostic(rc_ov) == "overlapping lease");

    // 03: release frees region for reuse
    assert(io_zero::release_lease(pool, l1) == 0 && pool.active_count == 1);
    assert(io_zero::lend_until(pool, 2, 6, l3) == 0 && pool.active_count == 2);
    print("E2E OK");
}
