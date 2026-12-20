import std;
import crypto_pkcs12 from "..";

fn main() {
    var raw: u8[>..] = [];
    assert(crypto_pkcs12::make_bundle("pass123", "SALT", "CERT-LEAF-01", raw));

    var b = crypto_pkcs12::PfxBundle { .. };
    assert(crypto_pkcs12::open_bundle(raw[..], "pass123", b) == 0 && b.verified && b.cert_bytes[..] == "CERT-LEAF-01");

    // Wrong password rejected without delivering cert_bytes
    let rc_w = crypto_pkcs12::open_bundle(raw[..], "wrong", b);
    assert(rc_w == 3 && !b.verified && b.cert_bytes[..] == "" && crypto_pkcs12::pkcs12_diagnostic(rc_w) == "mac_verification_failed");

    // Single-byte tamper rejected
    var tampered = str(raw[..]);
    tampered[10] ^= 1;
    assert(crypto_pkcs12::open_bundle(tampered[..], "pass123", b) == 3 && !b.verified);

    // Invalid make_bundle args, bad header/version/length rejected
    var dummy: u8[>..] = [];
    assert(!crypto_pkcs12::make_bundle("p", "S", "c", dummy));
    assert(crypto_pkcs12::open_bundle("bad", "pass123", b) == 1);
    var bad_v = str(raw[..]);
    bad_v[3] = 2;
    assert(crypto_pkcs12::open_bundle(bad_v[..], "pass123", b) == 2);
    var bad_l = str(raw[..]);
    bad_l[8] = 0;
    assert(crypto_pkcs12::open_bundle(bad_l[..], "pass123", b) == 1);
    print("E2E OK");
}
