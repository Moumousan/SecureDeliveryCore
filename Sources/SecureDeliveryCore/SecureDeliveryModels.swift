//
//  SecureDeliveryModels.swift
//  SecureDeliveryCore
//
//  Created by SNI on 2025/12/14.
//


import Foundation

// MARK: - 汎用ペイロード種別（ArtFrame / 電子書籍 / その他）

public enum PayloadKind: String, Codable, Sendable {
    case artFramePresetPackage   // ArtFrame 用プリセットパック
    case ebookSupplementPackage  // 電子書籍の付録パック
    case genericData             // その他アプリ固有データ
}

// MARK: - アクセス制御ポリシー

public enum AccessPolicy: String, Codable, Sendable {
    case `public`          // 誰でも取得可能
    case subscriptionOnly  // サブスク加入者のみ
    case singlePurchase    // 個別購入者のみ
    case internalPreview   // テスト・社内のみ
}

// MARK: - 有効期間（例：28日ロックなどに利用）

public struct ValidityWindow: Codable, Sendable {
    public var validFrom: Date?
    public var validUntil: Date?

    public init(validFrom: Date? = nil, validUntil: Date? = nil) {
        self.validFrom = validFrom
        self.validUntil = validUntil
    }

    public func isCurrentlyValid(now: Date = .init()) -> Bool {
        if let from = validFrom, now < from { return false }
        if let until = validUntil, now > until { return false }
        return true
    }
}

// MARK: - デリバリーマニフェスト（1パック分）

public struct DeliveryManifest: Codable, Sendable, Identifiable {
    /// 例: "artframe-2025-kyoto-autumn-01"
    public var id: String
    /// マニフェスト自身のバージョン（"1.0.0" など）
    public var version: String
    public var kind: PayloadKind
    public var title: String
    public var summary: String?
    public var createdAt: Date
    public var validity: ValidityWindow
    public var accessPolicy: AccessPolicy

    /// ペイロードデータの SHA256 (HEX 文字列)
    public var payloadSHA256: String
    /// コンテナ内でのペイロード相対パス (例: "payload.bin")
    public var payloadPath: String

    public init(
        id: String,
        version: String,
        kind: PayloadKind,
        title: String,
        summary: String? = nil,
        createdAt: Date,
        validity: ValidityWindow,
        accessPolicy: AccessPolicy,
        payloadSHA256: String,
        payloadPath: String
    ) {
        self.id = id
        self.version = version
        self.kind = kind
        self.title = title
        self.summary = summary
        self.createdAt = createdAt
        self.validity = validity
        self.accessPolicy = accessPolicy
        self.payloadSHA256 = payloadSHA256
        self.payloadPath = payloadPath
    }
}

// MARK: - 署名情報

public struct SignatureBlock: Codable, Sendable {
    /// 公開鍵のID（どの鍵で署名したか）
    public var keyID: String
    /// 例: "ed25519"
    public var algorithm: String
    /// 署名データ（Base64）
    public var signatureBase64: String

    public init(
        keyID: String,
        algorithm: String,
        signatureBase64: String
    ) {
        self.keyID = keyID
        self.algorithm = algorithm
        self.signatureBase64 = signatureBase64
    }
}

// MARK: - 暗号化ヘッダ（v0 では .none だけ使用）

public enum EncryptionScheme: String, Codable, Sendable {
    case none           // 暗号化なし（署名＋ハッシュのみ）
    case symmetricAEAD  // 将来: AES-GCM / ChaChaPoly など
    case hybridEnvelope // 将来: 公開鍵 + 共通鍵のハイブリッド
}

public struct EncryptionHeader: Codable, Sendable {
    public var scheme: EncryptionScheme
    /// 暗号化に使った鍵ID（必要な場合のみ）
    public var keyID: String?
    /// AEAD の nonce など
    public var nonceBase64: String?
    /// その他アルゴリズム固有のメタ情報
    public var extraInfo: [String:String]?

    public init(
        scheme: EncryptionScheme,
        keyID: String? = nil,
        nonceBase64: String? = nil,
        extraInfo: [String:String]? = nil
    ) {
        self.scheme = scheme
        self.keyID = keyID
        self.nonceBase64 = nonceBase64
        self.extraInfo = extraInfo
    }
}

// MARK: - マニフェスト + 署名 + 暗号情報 まとめ

public struct SignedDeliveryEnvelope: Codable, Sendable {
    public var manifest: DeliveryManifest
    public var signature: SignatureBlock
    public var encryption: EncryptionHeader

    public init(
        manifest: DeliveryManifest,
        signature: SignatureBlock,
        encryption: EncryptionHeader = .init(scheme: .none)
    ) {
        self.manifest = manifest
        self.signature = signature
        self.encryption = encryption
    }
}
