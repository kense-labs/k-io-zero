import std;
import io_zero from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for s in 0..8 {
        for e in 0..9 {
            if (s + e) % 2 != 0 && s != 2 && e != 5 { continue; }
            var pool = io_zero::ZeroPool { capacity: 8, .. };
            var held = io_zero::Lease { .. };
            let _ = io_zero::lend_until(pool, 2, 5, held);
            let valid_bounds = s >= 0 && e > s && e <= 8;
            let disjoint = e <= 2 || s >= 5;
            let want = valid_bounds && disjoint;
            var got = io_zero::Lease { .. };
            let rc = io_zero::lend_until(pool, s, e, got);
            var ok = true;
            if want {
                if rc != 0 || got.id < 0 || pool.active_count != 2 { ok = false; }
            } else {
                if rc == 0 || got.id != -1 || pool.active_count != 1 { ok = false; }
            }
            law(k, want, rc == 0, ok);
            k += 1;
        }
    }
    var pool = io_zero::ZeroPool { capacity: 8, .. };
    var l1 = io_zero::Lease { .. };
    var l2 = io_zero::Lease { .. };
    let r1 = io_zero::lend_until(pool, 1, 4, l1);
    let r2 = io_zero::lend_until(pool, 5, 8, l2);
    let ok1 = r1 == 0 && r2 == 0 && io_zero::is_leased(pool, 2, 3) && !io_zero::is_leased(pool, 4, 5)
        && io_zero::leased_bytes(pool) == 6 && io_zero::free_bytes(pool) == 2
        && io_zero::lease_slice("abcdefgh", l1) == "bcd";
    let rel = io_zero::release_all(pool);
    let ok2 = ok1 && rel == 2 && pool.active_count == 0 && io_zero::free_bytes(pool) == 8;
    law(k, true, ok2, ok2);
    k += 1;
}
