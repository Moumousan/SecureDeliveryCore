//
//  CryptoBackend.swift
//  SecureDeliveryCore
//
//  Created by SNI on 2025/12/14.
//


import Foundation

// MARK: - 暗号バックエンド種別（Metal 方式）

public enum CryptoBackend: Sendable {
    case none        // v0: 暗号化なし（プレーンテキスト）
    case cryptoKit   // 将来: CryptoKit ベースの実装
    case external    // 将来: PklSprout 等、外部モジュールを経由
}

// MARK: - 暗号エンジンプロトコル

public protocol SecurePayloadCryptoEngine: Sendable {
    /// 配信前（サーバ or 配布ツール側）で使う想定
    func encrypt(
        plaintext: Data,
        using keyID: String
    ) throws -> (ciphertext: Data, header: EncryptionHeader)

    /// 受信後（クライアント側）で使う想定
    func decrypt(
        ciphertext: Data,
        header: EncryptionHeader
    ) throws -> Data
}

// MARK: - v0 実装：暗号化しないエンジン

public struct PlaintextCryptoEngine: SecurePayloadCryptoEngine {

    public init() {}

    public func encrypt(
        plaintext: Data,
        using keyID: String
    ) throws -> (ciphertext: Data, header: EncryptionHeader) {
        // v0 では暗号化せず、そのまま返す
        let header = EncryptionHeader(
            scheme: .none,
            keyID: nil,
            nonceBase64: nil,
            extraInfo: nil
        )
        return (ciphertext: plaintext, header: header)
    }

    public func decrypt(
        ciphertext: Data,
        header: EncryptionHeader
    ) throws -> Data {
        // 暗号化されていない前提なので、そのまま返す
        ciphertext
    }
}

// MARK: - Factory（Metal の RendererFactory と同じイメージ）

public enum SecureCryptoFactory {

    public static func make(
        preferred backend: CryptoBackend = .none
    ) -> any SecurePayloadCryptoEngine {
        switch backend {
        case .none:
            return PlaintextCryptoEngine()

        case .cryptoKit:
            // 将来、CryptoKit を使った実装を入れる。
            // まだないので v0 ではプレーンにフォールバック。
            return PlaintextCryptoEngine()

        case .external:
            // 将来、PklSprout 連携などを入れる。
            return PlaintextCryptoEngine()
        }
    }
}