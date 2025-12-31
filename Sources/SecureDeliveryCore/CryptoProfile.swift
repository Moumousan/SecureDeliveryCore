//
//  CryptoProfile.swift
//  SecureDeliveryCore
//
//  Created by SNI on 2025/12/31.
//


// SecureCryptoProfile.swift
// SecureDeliveryCore

import Foundation

/// どの暗号スキームで、どの鍵IDを使うかをまとめたプロファイル。
public struct CryptoProfile: Codable, Sendable {
    /// 設定名（例: "dev-default", "prod-artframe" など）
    public var id: String

    /// 使用する暗号スキーム（EncryptionScheme は Models 側に既に定義済み）
    public var scheme: EncryptionScheme

    /// 既定で使う鍵ID（例: "default", "artframe-store-key-01"）
    public var defaultKeyID: String?

    public init(
        id: String,
        scheme: EncryptionScheme = .none,
        defaultKeyID: String? = nil
    ) {
        self.id = id
        self.scheme = scheme
        self.defaultKeyID = defaultKeyID
    }
}
