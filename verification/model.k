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
}
