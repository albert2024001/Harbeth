//
//  C7Highlights.swift
//  Harbeth
//
//  Created by mac on 2025/9/4.
//

import Foundation

/// 高光增强滤镜，参考苹果相机风格 (-1 ~ 1)
public struct C7Highlights: C7FilterProtocol {
    
    /// 强度范围 -1.0 ~ 1.0，默认 0.0
    public static let range: ParameterRange<Float, Self> = .init(min: -1.0, max: 1.0, value: 0.0)
    
    /// 高光增强强度
    @Clamping(-1.0...1.0) public var intensity: Float = range.value
    
    /// 返回 Metal kernel
    public var modifier: Modifier {
        return .compute(kernel: "C7Highlights")
    }
    
    /// 滤镜参数数组
    public var factors: [Float] {
        return [intensity]
    }
    
    /// 初始化
    public init(intensity: Float = range.value) {
        self.intensity = intensity
    }
}
