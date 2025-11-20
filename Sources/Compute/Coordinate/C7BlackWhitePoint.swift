//
//  C7BlackWhitePoint.swift
//  Harbeth
//
//  Created by mac on 2025/9/4.
//

import Foundation
public struct C7BlackWhitePoint: C7FilterProtocol {

    @Clamping(0...1) public var blackPoint: Float = 0.0
    @Clamping(0...1) public var whitePoint: Float = 1.0
    @Clamping(-1...1) public var contrast: Float = 0.0  // 曲线强度

    public var modifier: Modifier {
        return .compute(kernel: "C7BlackWhitePoint")
    }

    public var factors: [Float] {
        return [blackPoint, whitePoint, contrast]
    }

    public init(blackPoint: Float = 0.0, whitePoint: Float = 1.0, contrast: Float = 0.0) {
        self.blackPoint = blackPoint
        self.whitePoint = whitePoint
        self.contrast = contrast
    }
}
