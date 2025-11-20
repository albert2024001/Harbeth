//
//  C7Vignette2.swift
//  Harbeth
//
//  Created by mac on 2025/9/4.
//

import Foundation

public struct C7Vignette2: C7FilterProtocol {
    
    
    public static let range: ParameterRange<Float, Self> = .init(min: 0.0, max: 2.0, value: 0.0)
    
    /// 晕影强度 (0.0 ~ 4.0，常用 0.0 ~ 1.5)
    public var intensity: Float = 0.0
    
    /// 保持中心亮度的半径 (0.0 ~ 1.0)
    public var radius: Float = 0.5
    
    /// 边缘过渡柔和度 (0.0 ~ 1.0)
    public var softness: Float = 0.45
    
   
    /// 多输入纹理
    public var otherInputTextures: C7InputTextures = []
    
    /// 是否需要总像素因子
    public var hasCount: Bool = false
    
    /// 使用的 Metal kernel 名称
    public var modifier: Modifier {
        return .compute(kernel: "C7Vignette2")
    }
    
    /// Swift 层传递给 Metal 的参数
    public var factors: [Float] {
        return [
            intensity,
            radius,
            softness
        ]
    }
    
    public init(intensity: Float = 1.0,
                radius: Float = 0.125,
                softness: Float = 0.45) {
        self.intensity = intensity
        self.radius = radius
        self.softness = softness
    }
}


