namespace digest_murmur;
import std;
struct State { width: i64 = 0, a: u64 = 0, b: u64 = 0, count: u64 = 0, tail: u8[16] = [0; 16] }
inline fn murmur_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "unsupported algorithm"; } return "inactive context"; }
inline fn digest_size(alg: const u8[:]) -> i64 {
    if alg == "Murmur3-x86-32" { return 4; }
    if alg == "Murmur3-x64-128" { return 16; }
    return 0;
}
fn init(st: State&, alg: const u8[:], seed: u32) -> i64 {
    let width = digest_size(alg);
    if width == 0 { return 1; }
    st = State { width: width, a: seed, b: seed, .. };
    return 0;
}
inline fn reset(st: State&, seed: u32) -> i64 {
    if st.width == 0 { return 2; }
    st.a = seed as u64;
    st.b = seed as u64;
    st.count = 0;
    return 0;
}
inline fn ld32(b: const u8[:], o: i64) -> u32 {
    return (b[o] as u32) | ((b[o + 1] as u32) << 8) | ((b[o + 2] as u32) << 16) | ((b[o + 3] as u32) << 24);
}
inline fn ld64(b: const u8[:], o: i64) -> u64 {
    return (b[o] as u64) | ((b[o + 1] as u64) << 8) | ((b[o + 2] as u64) << 16) | ((b[o + 3] as u64) << 24)
         | ((b[o + 4] as u64) << 32) | ((b[o + 5] as u64) << 40) | ((b[o + 6] as u64) << 48) | ((b[o + 7] as u64) << 56);
}
inline fn word_tail(s: const u8[:], lo: i64, hi: i64) -> u64 {
    var x: u64 = 0; var i = lo; var sh = 0;
    while i >= 0 && i < hi && i < 16 { x |= (s[i] as u64) << sh; i += 1; sh += 8; }
    return x;
}
inline fn mix(st: State&, n: i64) {
    if st.width == 4 {
        let k = word_tail(st.tail[..], 0, n) as! u32; var x = st.a as! u32;
        x ^= rotl(k * 0xcc9e2d51, 15) * 0x1b873593;
        if n == 4 { x = rotl(x, 13) * 5 + 0xe6546b64; } st.a = x as u64; return;
    }
    let c1: u64 = 0x87c37b91114253d5; let c2: u64 = 0x4cf5ad432745937f;
    let hi1 = if n < 8 { n } else { 8 };
    st.a ^= rotl(word_tail(st.tail[..], 0, hi1) * c1, 31) * c2;
    if n == 16 { st.a = (rotl(st.a, 27) + st.b) * 5 + 0x52dce729; }
    if n > 8 { st.b ^= rotl(word_tail(st.tail[..], 8, n) * c2, 33) * c1; }
    if n == 16 { st.b = (rotl(st.b, 31) + st.a) * 5 + 0x38495ab5; }
}
fn update(st: State&, s: const u8[:]) -> i64 {
    if st.width == 0 { return 2; }
    let n = s.len;
    if n == 0 { return 0; }
    var pos: i64 = 0;
    let w = st.width;
    let rem = (st.count & ((w - 1) as u64)) as i64;
    if rem > 0 {
        let need = w - rem;
        let take = if n < need { n } else { need };
        for i in take { st.tail[(rem + i) & 15] = s[i]; }
        pos = take;
        if rem + take == w { mix(st, w); }
    }
    if w == 4 {
        var h = st.a as! u32;
        while pos + 4 <= n {
            let k = ld32(s, pos);
            h ^= rotl(k * 0xcc9e2d51, 15) * 0x1b873593;
            h = rotl(h, 13) * 5 + 0xe6546b64;
            pos += 4;
        }
        st.a = h as u64;
    } else {
        let c1: u64 = 0x87c37b91114253d5; let c2: u64 = 0x4cf5ad432745937f;
        var a = st.a; var b = st.b;
        while pos + 16 <= n {
            a ^= rotl(ld64(s, pos) * c1, 31) * c2;
            a = (rotl(a, 27) + b) * 5 + 0x52dce729;
            b ^= rotl(ld64(s, pos + 8) * c2, 33) * c1;
            b = (rotl(b, 31) + a) * 5 + 0x38495ab5;
            pos += 16;
        }
        st.a = a; st.b = b;
    }
    if pos < n {
        let left = n - pos;
        for i in left { st.tail[i & 15] = s[pos + i]; }
    }
    st.count += n as u64;
    return 0;
}
inline fn avalanche(input: u64) -> u64 { var x = input; x ^= x >> 33; x *= 0xff51afd7ed558ccd; x ^= x >> 33; x *= 0xc4ceb9fe1a85ec53; return x ^ (x >> 33); }
inline fn hash32(s: const u8[:], seed: u32) -> u32 {
    let n = s.len;
    var h = seed;
    var pos: i64 = 0;
    while pos + 4 <= n {
        let k = ld32(s, pos);
        h ^= rotl(k * 0xcc9e2d51, 15) * 0x1b873593;
        h = rotl(h, 13) * 5 + 0xe6546b64;
        pos += 4;
    }
    let rem = n - pos;
    if rem > 0 {
        var k: u32 = 0;
        if rem >= 3 { k ^= (s[pos + 2] as u32) << 16; }
        if rem >= 2 { k ^= (s[pos + 1] as u32) << 8; }
        k ^= s[pos] as u32;
        h ^= rotl(k * 0xcc9e2d51, 15) * 0x1b873593;
    }
    h ^= n as! u32;
    h ^= h >> 16; h *= 0x85ebca6b; h ^= h >> 13; h *= 0xc2b2ae35; h ^= h >> 16;
    return h;
}
inline fn hash128_pair(s: const u8[:], seed: u32, out_a: u64&, out_b: u64&) {
    let n = s.len;
    let c1: u64 = 0x87c37b91114253d5;
    let c2: u64 = 0x4cf5ad432745937f;
    var a: u64 = seed as u64;
    var b: u64 = seed as u64;
    var pos: i64 = 0;
    while pos + 16 <= n {
        a ^= rotl(ld64(s, pos) * c1, 31) * c2;
        a = (rotl(a, 27) + b) * 5 + 0x52dce729;
        b ^= rotl(ld64(s, pos + 8) * c2, 33) * c1;
        b = (rotl(b, 31) + a) * 5 + 0x38495ab5;
        pos += 16;
    }
    let rem = n - pos;
    if rem > 0 {
        var k1: u64 = 0;
        var k2: u64 = 0;
        let hi1 = if rem < 8 { rem } else { 8 };
        var i: i64 = 0;
        var sh: i64 = 0;
        while i < hi1 { k1 |= (s[pos + i] as u64) << sh; i += 1; sh += 8; }
        a ^= rotl(k1 * c1, 31) * c2;
        if rem > 8 {
            i = 8; sh = 0;
            while i < rem { k2 |= (s[pos + i] as u64) << sh; i += 1; sh += 8; }
            b ^= rotl(k2 * c2, 33) * c1;
        }
    }
    let nu = n as u64;
    a ^= nu; b ^= nu; a += b; b += a; a = avalanche(a); b = avalanche(b); a += b; b += a;
    out_a = a;
    out_b = b;
}
inline fn hash64(s: const u8[:], seed: u32) -> u64 {
    var a: u64 = 0;
    var b: u64 = 0;
    hash128_pair(s, seed, a, b);
    return a;
}
fn finish(st: const State&, out: u8[>..]&) -> i64 {
    if st.width == 0 { return 2; }
    var v = st;
    let n = (v.count & ((v.width - 1) as u64)) as i64;
    if n > 0 { mix(v, n); }
    if v.width == 4 {
        var h = (v.a ^ v.count) as! u32; h ^= h >> 16; h *= 0x85ebca6b; h ^= h >> 13; h *= 0xc2b2ae35; h ^= h >> 16;
        var b4: u8[4] = [(h & 255) as! u8, ((h >> 8) & 255) as! u8, ((h >> 16) & 255) as! u8, (h >> 24) as! u8];
        out.append(b4[..]);
    } else {
        v.a ^= v.count; v.b ^= v.count; v.a += v.b; v.b += v.a; v.a = avalanche(v.a); v.b = avalanche(v.b); v.a += v.b; v.b += v.a;
        var b16: u8[16] = [0; 16];
        for i in 8 { b16[i] = ((v.a >> (i << 3)) & 255) as! u8; b16[8 + i] = ((v.b >> (i << 3)) & 255) as! u8; }
        out.append(b16[..]);
    }
    return 0;
}
inline fn mix_bytes(alg: const u8[:], s: const u8[:], seed: u32, out: u8[>..]&) -> i64 {
    if alg == "Murmur3-x86-32" {
        let h = hash32(s, seed);
        var b4: u8[4] = [(h & 255) as! u8, ((h >> 8) & 255) as! u8, ((h >> 16) & 255) as! u8, (h >> 24) as! u8];
        out.append(b4[..]);
        return 0;
    }
    if alg == "Murmur3-x64-128" {
        var a: u64 = 0; var b: u64 = 0;
        hash128_pair(s, seed, a, b);
        var b16: u8[16] = [0; 16];
        for i in 8 { b16[i] = ((a >> (i << 3)) & 255) as! u8; b16[8 + i] = ((b >> (i << 3)) & 255) as! u8; }
        out.append(b16[..]);
        return 0;
    }
    return 1;
}
inline fn hex_digest(alg: const u8[:], s: const u8[:], seed: u32, out: u8[>..]&) -> i64 {
    let hex = "0123456789abcdef";
    var raw = str("");
    let rc = mix_bytes(alg, s, seed, raw);
    if rc != 0 { return rc; }
    var buf: u8[32] = [0; 32];
    let n = raw.len;
    for i in n {
        let v = raw[i] as i64;
        buf[i * 2] = hex[(v >> 4) & 15];
        buf[i * 2 + 1] = hex[v & 15];
    }
    out.append(buf[0..n * 2]);
    return 0;
}
