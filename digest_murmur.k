namespace digest_murmur;
import std;
struct State { width: i64 = 0, a: u64 = 0, b: u64 = 0, count: u64 = 0, tail: u8[16] = [0; 16] }
fn murmur_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "unsupported algorithm"; } return "inactive context"; }
fn init(st: State&, alg: const u8[:], seed: u32) -> i64 {
    let width = if alg == "Murmur3-x86-32" { 4 } else if alg == "Murmur3-x64-128" { 16 } else { 0 };
    if width == 0 { return 1; } st = State { width: width, a: seed, b: seed, .. }; return 0;
}
fn word(s: const u8[:]) -> u64 { var x: u64 = 0; for c, j in s { x |= (c as u64) << (8 * j); } return x; }
fn mix(st: State&, n: i64) {
    if st.width == 4 {
        let k = word(st.tail[0..n]) as u32; var x = st.a as u32;
        x ^= rotl(k * 0xcc9e2d51, 15) * 0x1b873593;
        if n == 4 { x = rotl(x, 13) * 5 + 0xe6546b64; } st.a = x; return;
    }
    let c1: u64 = 0x87c37b91114253d5; let c2: u64 = 0x4cf5ad432745937f;
    st.a ^= rotl(word(st.tail[0..min(n, 8)]) * c1, 31) * c2;
    if n == 16 { st.a = (rotl(st.a, 27) + st.b) * 5 + 0x52dce729; }
    if n > 8 { st.b ^= rotl(word(st.tail[8..n]) * c2, 33) * c1; }
    if n == 16 { st.b = (rotl(st.b, 31) + st.a) * 5 + 0x38495ab5; }
}
fn update(st: State&, s: const u8[:]) -> i64 {
    if st.width == 0 { return 2; }
    for c in s { let j = (st.count & (st.width - 1) as u64) as i64; st.tail[j] = c; st.count += 1; if j + 1 == st.width { let n = st.width; mix(st, n); } }
    return 0;
}
fn avalanche(input: u64) -> u64 { var x = input; x ^= x >> 33; x *= 0xff51afd7ed558ccd; x ^= x >> 33; x *= 0xc4ceb9fe1a85ec53; return x ^ (x >> 33); }
fn finish(st: const State&, out: u8[>..]&) -> i64 {
    if st.width == 0 { return 2; } var v = st; let n = (v.count & ((v.width - 1) as u64)) as i64; if n > 0 { mix(v, n); }
    if v.width == 4 {
        var h = (v.a ^ v.count) as! u32; h ^= h >> 16; h *= 0x85ebca6b; h ^= h >> 13; h *= 0xc2b2ae35; h ^= h >> 16;
        for i in 4 { out.push((h >> (8 * i)) as! u8); }
    } else {
        v.a ^= v.count; v.b ^= v.count; v.a += v.b; v.b += v.a; v.a = avalanche(v.a); v.b = avalanche(v.b); v.a += v.b; v.b += v.a;
        for x in [v.a, v.b] { for i in 8 { out.push((x >> (8 * i)) as! u8); } }
    }
    return 0;
}
fn mix_bytes(alg: const u8[:], s: const u8[:], seed: u32, out: u8[>..]&) -> i64 {
    var st = State { .. }; let rc = init(st, alg, seed); if rc != 0 { return rc; } update(st, s); return finish(st, out);
}
