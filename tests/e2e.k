import std;
import digest_murmur from "..";
fn main() {
    var out = str(""); assert(digest_murmur::mix_bytes("Murmur3-x86-32", "abc", 0, out) == 0 && out[..] == "\xfa\x93\xdd\xb3");
    var st = digest_murmur::State { .. }; assert(digest_murmur::init(st, "Murmur3-x64-128", 0) == 0);
    digest_murmur::update(st, "a"); assert(digest_murmur::murmur_diagnostic(digest_murmur::init(st, "bad", 0)) == "unsupported algorithm");
    digest_murmur::update(st, "bc"); assert(digest_murmur::finish(st, out) == 0 && out[4..] == "\x67\x78\xad\x3f\x3f\x3f\x96\xb4\x52\x2d\xca\x26\x41\x74\xa2\x3b");
    var other = str(""); assert(digest_murmur::finish(st, other) == 0 && other[..] == out[4..]); print("E2E OK");
}
