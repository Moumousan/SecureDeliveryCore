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



