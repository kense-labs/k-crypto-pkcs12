namespace crypto_pkcs12_core;

import std;

fn mac64(password: const u8[:], salt: const u8[:], payload: const u8[:]) -> u64 {
    var h: u64 = 0xcbf29ce484222325;
    for i in password.len {
        h ^= (password[i] as u64) + 0x11;
        h *= 0x100000001b3;
    }
    h ^= 0xa5a5a5a55a5a5a5a;
    for i in salt.len {
        h ^= salt[i] as u64;
        h *= 0x100000001b3;
    }
    for i in payload.len {
        h ^= payload[i] as u64;
        h *= 0x100000001b3;
    }
    h ^= h >> 33;
    h *= 0xff51afd7ed558ccd;
    h ^= h >> 33;
    return h;
}
