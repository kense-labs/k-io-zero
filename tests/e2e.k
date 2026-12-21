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

    // 04: invalid range, invalid release, and full lease table
    var lx = io_zero::Lease { .. };
    let rc_inv = io_zero::lend_until(pool, 5, 5, lx);
    assert(rc_inv == 1 && io_zero::zero_diagnostic(rc_inv) == "invalid borrow range");
    assert(io_zero::release_lease(pool, lx) == 1);
    assert(io_zero::zero_diagnostic(0) == "ok");
    var full_pool = io_zero::ZeroPool { capacity: 64, .. };
    for i in 16 {
        var li = io_zero::Lease { .. };
        assert(io_zero::lend_until(full_pool, i * 2, i * 2 + 1, li) == 0);
    }
    let rc_full = io_zero::lend_until(full_pool, 40, 42, lx);
    assert(rc_full == 3 && io_zero::zero_diagnostic(rc_full) == "lease table full");

    // 05: is_leased, leased_bytes, free_bytes, lease_slice, release_all
    assert(io_zero::is_leased(pool, 3, 5) && !io_zero::is_leased(pool, 0, 2));
    assert(io_zero::leased_bytes(pool) == 10 && io_zero::free_bytes(pool) == 6);
    assert(io_zero::lease_slice("0123456789abcdef", l3) == "2345");
    assert(io_zero::release_all(pool) == 2 && pool.active_count == 0 && io_zero::leased_bytes(pool) == 0);
    print("E2E OK");
}
