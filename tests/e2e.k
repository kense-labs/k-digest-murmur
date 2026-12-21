import std;
import digest_murmur from "..";
fn main() {
    var out = str(""); assert(digest_murmur::mix_bytes("Murmur3-x86-32", "abc", 0, out) == 0 && out[..] == "\xfa\x93\xdd\xb3");
    var st = digest_murmur::State { .. }; assert(digest_murmur::init(st, "Murmur3-x64-128", 0) == 0);
    digest_murmur::update(st, "a"); assert(digest_murmur::murmur_diagnostic(digest_murmur::init(st, "bad", 0)) == "unsupported algorithm");
    digest_murmur::update(st, "bc"); assert(digest_murmur::finish(st, out) == 0 && out[4..] == "\x67\x78\xad\x3f\x3f\x3f\x96\xb4\x52\x2d\xca\x26\x41\x74\xa2\x3b");
    var other = str(""); assert(digest_murmur::finish(st, other) == 0 && other[..] == out[4..]); var m32 = str(""); assert(digest_murmur::mix_bytes("Murmur3-x86-32", "0123456789abcdef0123", 0, m32) == 0 && m32.len == 4);
    var m128 = str(""); assert(digest_murmur::mix_bytes("Murmur3-x64-128", "0123456789abcdef0123456789", 0, m128) == 0 && m128.len == 16);
    var st2 = digest_murmur::State { .. }; assert(digest_murmur::init(st2, "Murmur3-x64-128", 0) == 0 && digest_murmur::update(st2, "01234") == 0 && digest_murmur::update(st2, "56789abcdef0123456789") == 0);
    var m128b = str(""); assert(digest_murmur::finish(st2, m128b) == 0 && m128[..] == m128b[..]);
    var st3 = digest_murmur::State { .. }; assert(digest_murmur::update(st3, "a") == 2 && digest_murmur::finish(st3, m128b) == 2);
    print("E2E OK");
}
