//
//  SecureCryptoFactory.swift
//  SecureDeliveryCore
//
//  Created by SNI on 2025/12/31.
//

import Foundation

/// CryptoProfile から適切なエンジンを生成するファクトリ
public enum SecureCryptoFactory {

    public static func make(for profile: CryptoProfile) -> any SecureCryptoEngine {
        switch profile.scheme {
        case .none:
            // v0: 暗号なし
            return PlaintextCryptoEngine()

        case .symmetricAEAD, .hybridEnvelope:
            // 将来ここに本物の実装を追加
            // いまはクラッシュさせておく方が安全
            fatalError("Encryption scheme \(profile.scheme) is not implemented in v0")
        }
    }
}
