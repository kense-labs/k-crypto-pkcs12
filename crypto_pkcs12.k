namespace crypto_pkcs12;

import std;
import .internal.crypto_pkcs12_core;

struct PfxBundle {
    version:    i64      = 0,
    cert_bytes: u8[..63] = "",
    verified:   bool     = false,
}

inline fn pkcs12_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed_pfx"; }
    if rc == 2 { return "unsupported_pfx_version"; }
    return "mac_verification_failed";
}

inline fn make_bundle(password: const u8[:], salt: const u8[:], cert: const u8[:], out: u8[>..]&) -> bool {
    out.clear();
    if salt.len != 4 || cert.len == 0 || cert.len > 63 {
        return false;
    }
    // Format: "PFX3" (4) + salt (4) + cert_len (1) + cert + mac64_le (8)
    out.append("PFX");
    out.push(3);
    out.append(salt);
    out.push(cert.len as! u8);
    out.append(cert);
    let mac = crypto_pkcs12_core::mac64(password, salt, cert);
    for i in 8 {
        out.push(((mac >> (i * 8)) & 0xff) as! u8);
    }
    return true;
}

inline fn open_bundle(raw: const u8[:], password: const u8[:], out: PfxBundle&) -> i64 {
    out = PfxBundle { .. };
    if raw.len < 17 || raw[0] != 80 || raw[1] != 70 || raw[2] != 88 {
        return 1;
    }
    let ver = raw[3] as i64;
    if ver != 3 {
        return 2;
    }
    let salt = raw[4..8];
    let clen = raw[8] as i64;
    if clen == 0 || clen > 63 || 9 + clen + 8 != raw.len {
        return 1;
    }
    let cert = raw[9..9 + clen];
    let want_mac = crypto_pkcs12_core::mac64(password, salt, cert);
    var diff: u8 = 0;
    for i in 8 {
        let got_b = raw[9 + clen + i];
        let want_b = ((want_mac >> (i * 8)) & 0xff) as! u8;
        diff |= got_b ^ want_b;
    }
    if diff != 0 {
        return 3;
    }
    out = PfxBundle { version: ver, cert_bytes: cert, verified: true };
    return 0;
}
