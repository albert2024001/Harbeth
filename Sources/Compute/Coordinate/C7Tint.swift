//
//  C7Tint.swift
//  Harbeth
//
//  Created by mac on 2025/9/4.
//

import Foundation
/// 色调滤镜（Tint）
/// tint: -200 ~ 200，负值偏绿，正值偏红
public struct C7Tint: C7FilterProtocol {
    
    public static let range: ParameterRange<Float, Self> = .init(min: -200, max: 200, value: 0)
    
    @Clamping(range.min...range.max)
    public var tint: Float = 0
    
    public var modifier: Modifier {
        return .compute(kernel: "C7Tint")
    }
    
    public var factors: [Float] {
        return [tint]
    }
    
    public init(tint: Float = 0) {
        self.tint = tint
    }
}
