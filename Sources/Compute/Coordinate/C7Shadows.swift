//
//  C7Shadows.swift
//  Harbeth
//
//  Created by mac on 2025/9/4.
//

import Foundation
/// 阴影滤镜（Shadows）
public struct C7Shadows: C7FilterProtocol {
    
    /// 参数范围 0~1
    public static let range: ParameterRange<Float, Self> = .init(min: 0.0, max: 1.0, value: 0.0)
    
    /// 阴影增强强度
    @Clamping(0.0...1.0)
    public var intensity: Float = range.value
    
    public var modifier: Modifier {
        return .compute(kernel: "C7Shadows")
    }
    
    public var factors: [Float] {
        return [intensity]
    }
    
    public init(intensity: Float = range.value) {
        self.intensity = intensity
    }
}
