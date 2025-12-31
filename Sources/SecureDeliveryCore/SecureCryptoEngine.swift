//
//  SecureCryptoEngine.swift
//  SecureDeliveryCore
//
//  Created by SNI on 2025/12/31.
//


// SecureCryptoEngine.swift
// SecureDeliveryCore

import Foundation

/// 暗号エンジン共通インターフェイス
public protocol SecureCryptoEngine {
    /// 平文を暗号化して ciphertext + 暗号ヘッダを返す
    func encrypt(
        plaintext: Data,
        using keyID: String
    ) throws -> (ciphertext: Data, header: EncryptionHeader)

    /// ciphertext を復号して平文を返す
    func decrypt(
        ciphertext: Data,
        header: EncryptionHeader
    ) throws -> Data
}

/// v0 用：暗号化しないダミー実装（平文のまま通す）
public struct PlaintextCryptoEngine: SecureCryptoEngine {

    public init() {}

    public func encrypt(
        plaintext: Data,
        using keyID: String
    ) throws -> (ciphertext: Data, header: EncryptionHeader) {

        let header = EncryptionHeader(
            scheme: .none,
            keyID: keyID,
            nonceBase64: nil,
            extraInfo: nil
        )
        return (plaintext, header)
    }

    public func decrypt(
        ciphertext: Data,
        header: EncryptionHeader
    ) throws -> Data {
        // scheme が .none 前提なので、そのまま返す
        return ciphertext
    }
}