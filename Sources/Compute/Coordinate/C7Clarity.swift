//
//  C7Clarity.swift
//  Harbeth
//
//  Created by mac on 2025/9/4.
//

import Foundation
public struct C7Clarity: C7FilterProtocol {
    
    /// 参数范围 0~2，默认 0.0
    public static let range: ParameterRange<Float, Self> = .init(min: 0.0, max: 2.0, value: 0.0)
    
    /// 清晰度强度
    public var intensity: Float = range.value
    
    /// 高斯半径
    public var radius: Float = 2.0
    
    /// 多输入纹理
    public var otherInputTextures: C7InputTextures = []
    
    /// 是否需要总像素因子
    public var hasCount: Bool = false
    
    /// 使用的 Metal kernel 名称
    public var modifier: Modifier {
        return .compute(kernel: "C7Clarity")
    }
    
    /// Swift 层传递给 Metal 的参数
    public var factors: [Float] {
        return [intensity, radius]
    }
    
    public init(intensity: Float = range.value,
                radius: Float = 2.0) {
        self.intensity = intensity
        self.radius = radius
    }
}
