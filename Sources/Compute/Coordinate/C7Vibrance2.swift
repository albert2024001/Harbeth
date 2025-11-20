//
//  C7Vibrance.swift
//  Harbeth
//
//  Created by mac on 2025/9/4.
//

import Foundation

/// 鲜明度滤镜 (Vibrance)
public struct C7Vibrance2: C7FilterProtocol {
    
    /// intensity: -1 ~ 1
    /// 负值降低弱饱和，正值增强弱饱和
    public static let range: ParameterRange<Float, Self> = .init(min: -1.0, max: 1.0, value: 0.0)
    
    @Clamping(-1.0...1.0)
    public var intensity: Float = 0.0
    
    public var modifier: Modifier {
        return .compute(kernel: "C7Vibrance2")
    }
    
    public var factors: [Float] {
        return [intensity]
    }
    
    public init(intensity: Float = 0.0) {
        self.intensity = intensity
    }
}
