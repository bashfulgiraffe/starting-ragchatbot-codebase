import Foundation
import CryptoKit

/// PINs never leave the device, so this is a simple salted SHA-256 — not
/// meant to withstand a hostile actor with filesystem access, just to avoid
/// storing PINs as plain text.
struct PINAuthService {
    func hash(pin: String) -> (hash: String, salt: String) {
        let salt = UUID().uuidString
        return (hash: digest(pin: pin, salt: salt), salt: salt)
    }

    func verify(pin: String, hash: String, salt: String) -> Bool {
        digest(pin: pin, salt: salt) == hash
    }

    private func digest(pin: String, salt: String) -> String {
        let data = Data((salt + pin).utf8)
        return SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
}
