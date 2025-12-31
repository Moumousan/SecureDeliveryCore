
//
//  ArtFrameCryptoProfile.swift
//  SecureDeliveryCore
//
//  Created by SNI on 2025/12/31.
//


//
//  ArtFrameCryptoProfile.swift
//  SecureDeliveryCore
//
//  Created by SNI on 2025/12/31.
//

import Foundation

/// ArtFrame 系の配信用プロファイル定義。
///
/// v0 では暗号化なし（署名 + ハッシュのみ）
/// 将来的に AES-GCM などに切り替える場合でも、
/// まずはここを書き換えれば全アプリに反映できる。
public enum ArtFrameCryptoProfile {

    /// v0: 暗号化なし・署名 + SHA256 のみ
    public static let plaintext: CryptoProfile = .init(
        backend: .none,
        allowedSchemes: [.none],
        defaultKeyID: nil,
        label: "artframe-v0-plaintext"
    )

    /// 将来: AES-GCM など対称暗号を使う場合のサンプル。
    ///
    /// 実際に実装するときは CryptoBackend.cryptoKit 対応や
    /// EncryptionScheme.symmetricAEAD の実装を追加する。
    public static let symmetricAEADTemplate: CryptoProfile = .init(
        backend: .cryptoKit,
        allowedSchemes: [.symmetricAEAD],
        defaultKeyID: "artframe-default-202x",
        label: "artframe-symmetric-aead"
    )
}
