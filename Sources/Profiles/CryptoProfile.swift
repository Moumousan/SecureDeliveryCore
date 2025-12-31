//
//  CryptoProfile.swift
//  SecureDeliveryCore
//
//  Created by SNI on 2025/12/31.
//


//
//  CryptoProfile.swift
//  SecureDeliveryCore
//
//  Created by SNI on 2025/12/31.
//

import Foundation

/// アプリ横断で使える「暗号プロファイル」の共通定義。
///
/// - どのバックエンドを優先するか
/// - どの暗号スキームを許可するか
/// - デフォルトの keyID は何か
///
/// など、「暗号エンジンの使い方のルール」をまとめて表現する。
public struct CryptoProfile: Sendable {

    /// 使用したい暗号バックエンド（Plain / CryptoKit / External…）
    public var backend: CryptoBackend

    /// 許可する暗号スキーム（none / symmetricAEAD / hybridEnvelope）
    public var allowedSchemes: [EncryptionScheme]

    /// デフォルトで使う鍵 ID（ない場合は nil）
    public var defaultKeyID: String?

    /// プロファイル識別用の任意ラベル（ログ用途など）
    public var label: String

    public init(
        backend: CryptoBackend,
        allowedSchemes: [EncryptionScheme],
        defaultKeyID: String? = nil,
        label: String
    ) {
        self.backend = backend
        self.allowedSchemes = allowedSchemes
        self.defaultKeyID = defaultKeyID
        self.label = label
    }

    /// v0 向けの「暗号なし・署名のみ」の汎用プロファイル。
    public static let plaintextGeneric = CryptoProfile(
        backend: .none,
        allowedSchemes: [.none],
        defaultKeyID: nil,
        label: "generic-plaintext"
    )
}

/// プロファイルの論理 ID。
/// 将来的に ArtFrame / Ebook / PklSprout… などをここで増やせる。
public enum SecureProfileID: String, Sendable {
    case generic
    case artFrame      // ArtFrame 用の配信プロファイル
    case ebook         // 電子書籍用プロファイル（将来）
}