//
//  C7BlackPoint.swift
//  Harbeth
//
//  Created by mac on 2025/9/4.
//

import Foundation
import Foundation

/// 黑点滤镜 (Apple 风格)
public struct C7BlackPoint: C7FilterProtocol {
    
    /// 黑点强度，-1 抬亮阴影，0 无效果，1 加深阴影
    public static let range: ParameterRange<Float, Self> = .init(min: -1.0, max: 1.0, value: 0.0)
    
    @Clamping(-1.0...1.0)
    public var blackPoint: Float = 0.0
    
    public var modifier: Modifier {
        return .compute(kernel: "C7BlackPoint")
    }
    
    public var factors: [Float] {
        return [blackPoint]
    }
    
    public init(blackPoint: Float = 0.0) {
        self.blackPoint = blackPoint
    }
}
