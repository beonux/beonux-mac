// SPDX-License-Identifier: MIT OR Apache-2.0

import CryptoKit
import Foundation

/// The two keys that sign Beonux, and whether a list of files carries their signatures.
///
/// macOS does the cryptography. It knows the quantum-safe signature, ML-DSA-87, from version 26 on. An older
/// macOS checks the first one only. Beonux itself always checks both when it updates.
struct Seal: Sendable {
    /// The Ed25519 key inside of the OpenPGP key E6A8C8FDEBD4A081C22C58F96BA711AF81E156AE.
    let first: Data
    /// The ML-DSA-87 key, as `openssl` writes a public key.
    let second: String

    static let beonux = Seal(
        first: Data(base64Encoded: "epfldBcwh1UBz9/0BGZ9q8GN+s73+9vbq3zv+TnPlgI=")!,
        // The file is built into the app. Without it there is no app to start.
        second: try! String(
            contentsOf: Bundle.module.url(forResource: "Keys/update-key", withExtension: "pem")!, encoding: .utf8)
    )

    /// Whether Beonux signed this list. A signature that cannot be read is a wrong one.
    func fits(_ list: Data, openPGP: Data, quantumSafe: Data) -> Bool {
        guard let key = try? Curve25519.Signing.PublicKey(rawRepresentation: first),
            let signature = Signature(openPGP), key.isValidSignature(signature.numbers, for: signature.digest(of: list))
        else { return false }
        var fits = true
        if #available(macOS 26.0, *) { fits = fitsSecond(list, quantumSafe) }
        return fits
    }

    @available(macOS 26.0, *)
    func fitsSecond(_ list: Data, _ signature: Data) -> Bool {
        let lines = second.split(separator: "\n").filter { !$0.hasPrefix("-") }.joined()
        // 22 bytes say which kind of key it is, and the key follows.
        guard let whole = Data(base64Encoded: lines), whole.count == 2614,
            let key = try? MLDSA87.PublicKey(rawRepresentation: whole.dropFirst(22))
        else { return false }
        return key.isValidSignature(signature, for: list, context: Data("beonux-update".utf8))
    }
}

/// One OpenPGP signature of a file, version 4, with an Ed25519 key and SHA-512 (RFC 4880, section 5.2.3).
struct Signature {
    /// Both numbers of the signature, 32 bytes each.
    let numbers: Data
    /// The part of the signature that is signed too.
    private let signed: Data

    init?(_ file: Data) {
        var bytes = Reader(Data(file))
        // One packet of kind 2 with a length of one byte is all that gpg writes here.
        guard bytes.take(1) == Data([0x88]), let length = bytes.number(1), let body = bytes.take(length), bytes.isEmpty
        else { return nil }
        var rest = Reader(body)
        // Version 4, the signature of a file, EdDSA, SHA-512.
        guard rest.take(4) == Data([4, 0, 22, 10]), let count = rest.number(2), rest.take(count) != nil,
            let unsigned = rest.number(2), rest.take(unsigned) != nil, rest.take(2) != nil,
            let r = rest.long(), let s = rest.long(), rest.isEmpty
        else { return nil }
        numbers = r + s
        signed = body.prefix(6 + count)
    }

    func digest(of list: Data) -> Data {
        let end = Data([4, 0xFF, 0, 0, UInt8(signed.count >> 8), UInt8(signed.count & 0xFF)])
        return Data(SHA512.hash(data: list + signed + end))
    }
}

/// Takes bytes from the front, and never more than there are.
struct Reader {
    private var rest: Data
    init(_ data: Data) { rest = data }
    var isEmpty: Bool { rest.isEmpty }

    mutating func take(_ count: Int) -> Data? {
        guard rest.count >= count else { return nil }
        defer { rest = Data(rest.dropFirst(count)) }
        return Data(rest.prefix(count))
    }

    mutating func number(_ size: Int) -> Int? {
        take(size)?.reduce(0) { $0 << 8 | Int($1) }
    }

    /// A number of up to 256 bits, with its length in bits before it, as 32 bytes.
    mutating func long() -> Data? {
        guard let bits = number(2), bits <= 256, let bytes = take((bits + 7) / 8) else { return nil }
        return Data(count: 32 - bytes.count) + bytes
    }
}
