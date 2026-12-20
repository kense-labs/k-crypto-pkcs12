import std;
import crypto_pkcs12 from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var base: u8[>..] = [];
    assert(crypto_pkcs12::make_bundle("secret", "1234", "MYCERT", base));
    var idx: i64 = 0;
    for pwd_ok in 2 {
        for ver_ok in 2 {
            for flip_cert in 2 {
                for flip_mac in 2 {
                    var raw = str(base[..]);
                    if ver_ok == 0 { raw[3] = 2; }
                    if flip_cert == 1 { raw[10] ^= 1; }
                    if flip_mac == 1 { raw[raw.len - 1] ^= 1; }
                    let pwd = if pwd_ok == 1 { "secret" } else { "other" };
                    let expected = pwd_ok == 1 && ver_ok == 1 && flip_cert == 0 && flip_mac == 0;
                    var b = crypto_pkcs12::PfxBundle { .. };
                    let rc = crypto_pkcs12::open_bundle(raw[..], pwd, b);
                    let actual = rc == 0;
                    let post = if expected {
                        b.verified && b.cert_bytes[..] == "MYCERT"
                    } else {
                        !b.verified && b.cert_bytes[..] == "" && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
