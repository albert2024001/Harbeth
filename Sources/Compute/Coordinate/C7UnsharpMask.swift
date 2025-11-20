//
//  C7UnsharpMask.swift
//  Harbeth
//
//  Created by mac on 2025/9/4.
//

import Foundation
import Metal


public struct C7UnsharpMask: C7FilterProtocol {
    
    /// 参数范围：-4.0 到 4.0，默认 0.0
    public static let range: ParameterRange<Float, Self> = .init(min: 0.0, max: 4.0, value: 0.0)
    
    /// 锐化强度（Unsharp Mask 强度）
    public var intensity: Float = range.value
    
    /// 模糊半径
    public var radius: Float = 2.0
    
    /// 多输入纹理
    public var otherInputTextures: C7InputTextures = []
    
    /// 是否需要总像素因子
    public var hasCount: Bool = false
    
    /// 使用的 Metal kernel 名称
    public var modifier: Modifier {
        return .compute(kernel: "C7UnsharpMask")
    }
    
    /// Swift 层使用的 factor
    public var factors: [Float] {
        return [intensity,radius]
    }
    

    
    public init(intensity: Float = range.value, radius: Int = 1) {
        self.intensity = intensity
        self.radius = Float(radius)
    }
    


}
