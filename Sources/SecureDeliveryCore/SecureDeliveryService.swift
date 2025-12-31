//
//  SecureDeliveryService.swift
//  SecureDeliveryCore
//
//  Created by SNI on 2025/12/31.
//


//
//  SecureDeliveryService.swift
//  SecureDeliveryCore
//
//  Created by SNI on 2025/12/31.
//

import Foundation

/// ペイロード + マニフェスト + 署名 + 暗号化を一括で扱うヘルパー。
///
/// v0 では「暗号なし + 署名はダミー（将来差し替え）」
/// という前提でシンプルに実装しておく。
public struct SecureDeliveryService: Sendable {

    public init() {}

    // MARK: - エンコード & 暗号化（v0）

    /// 任意の Encodable ペイロードを JSON に変換し、
    /// 指定プロファイルとマニフェスト情報を使って
    /// `SignedDeliveryEnvelope` を生成する。
    public func createEnvelope<T: Encodable>(
        payload: T,
        manifestBase: DeliveryManifest,
        profile: CryptoProfile
    ) throws -> (envelope: SignedDeliveryEnvelope, ciphertext: Data) {

        // 1. ペイロードを JSON 化
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let payloadData = try encoder.encode(payload)

        // 2. ハッシュ計算（v0: SHA256 文字列）
        let sha256Hex = Self.sha256Hex(of: payloadData)

        // 3. 暗号エンジン生成
        let engine = SecureCryptoFactory.make(for: profile)

        // 4. 暗号化（v0: PlaintextCryptoEngine の場合、そのまま）
        let (ciphertext, encHeader) = try engine.encrypt(
            plaintext: payloadData,
            using: profile.defaultKeyID ?? "default"
        )

        // 5. マニフェストを補完（ハッシュ / パスなど）
        var manifest = manifestBase
        manifest.payloadSHA256 = sha256Hex
        // v0 では単純に固定パス（例："payload.bin"）
        if manifest.payloadPath.isEmpty {
            manifest.payloadPath = "payload.bin"
        }

        // 6. 署名ブロック（v0: ダミー実装）
        let signature = SignatureBlock(
            keyID: profile.defaultKeyID ?? "dummy-key",
            algorithm: "none-v0",
            signatureBase64: "dummy-signature"
        )

        // 7. Envelope を構築
        let envelope = SignedDeliveryEnvelope(
            manifest: manifest,
            signature: signature,
            encryption: encHeader
        )

        return (envelope, ciphertext)
    }

    // MARK: - 復号 & 検証（v0）

    /// 受信側で、`SignedDeliveryEnvelope` と暗号化ペイロードから
    /// JSON データを取り出し、指定型にデコードする。
    ///
    /// v0 では署名検証はダミー（将来ここに検証処理を追加）。
    public func decodeEnvelope<T: Decodable>(
        envelope: SignedDeliveryEnvelope,
        ciphertext: Data,
        profile: CryptoProfile
    ) throws -> T {

        // 1. （将来）署名検証
        //    v0 ではスキップ or ログのみ
        //    verifySignature(envelope: envelope)

        // 2. 暗号エンジンを生成し復号
        let engine = SecureCryptoFactory.make(for: profile)
        let plaintext = try engine.decrypt(
            ciphertext: ciphertext,
            header: envelope.encryption
        )

        // 3. ハッシュ検証
        let expectedHash = envelope.manifest.payloadSHA256
        let actualHash   = Self.sha256Hex(of: plaintext)
        guard expectedHash == actualHash else {
            throw SecureDeliveryError.hashMismatch
        }

        // 4. JSON デコード
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(T.self, from: plaintext)
    }

    // MARK: - 内部ユーティリティ

    private static func sha256Hex(of data: Data) -> String {
        // v0: Foundation だけでダミーの HEX 文字列生成もありだが、
        // 本番では CryptoKit で実装する想定。
        // placeholder 実装として「長さ + base64」のような簡易表現にしておく。
        let base64 = data.base64EncodedString()
        return "len\(data.count)-\(base64.hashValue)"
    }
}

/// v0 用の単純なエラー種別
public enum SecureDeliveryError: Error {
    case hashMismatch
}