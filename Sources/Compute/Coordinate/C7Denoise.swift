//
//  C7Noise.swift
//  Harbeth
//
//  Created by mac on 2025/9/4.
//

import Foundation
/// 去噪滤镜（Denoise）
public struct C7Denoise: C7FilterProtocol {

    public static let range: ParameterRange<Float, Self> = .init(min: 0.0, max: 1.0, value: 0.0)

    /// 去噪强度
    public var intensity: Float = range.value

    public var modifier: Modifier {
        return .compute(kernel: "C7Denoise")
    }

    public var factors: [Float] {
        return [intensity]
    }

    public init(intensity: Float = range.value) {
        self.intensity = intensity
    }
}
