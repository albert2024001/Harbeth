//
//  C7Shadows.metal
//  Harbeth
//
//  Created by mac on 2025/9/4.
//


#include <metal_stdlib>
using namespace metal;

/// 单 pass 阴影提亮滤镜
/// intensity: 阴影提亮强度 (0~1)
/// 单独黑点调整（反转版）
/// blackPoint: 黑点强度 -1 ~ 1
kernel void C7Shadows(
    texture2d<half, access::write> outputTexture [[texture(0)]],
    texture2d<half, access::sample> inputTexture [[texture(1)]],
    constant float &blackPoint [[buffer(0)]], // -1 ~ 1
    uint2 gid [[thread_position_in_grid]]
) {
    uint width = inputTexture.get_width();
    uint height = inputTexture.get_height();
    if (gid.x >= width || gid.y >= height) return;

    constexpr sampler quadSampler(mag_filter::linear, min_filter::linear);
    float2 uv = float2(float(gid.x) / float(width), float(gid.y) / float(height));

    float4 srcColor4 = float4(inputTexture.sample(quadSampler, uv));
    float3 color = srcColor4.xyz;

    float bp = clamp(blackPoint, -1.0, 1.0);

    if (bp > 0.0) {
        // 反转后：抬亮阴影
        color = mix(color, sqrt(color), bp);
    } else if (bp < 0.0) {
        // 反转后：加深阴影
        color = (color - 0.0) / max(1.0 - 0.0, 1e-6); // normalize 0~1
        color = mix(color, pow(color, 1.0 + (-bp)), -bp);
    }

    color = clamp(color, 0.0, 1.0);
    outputTexture.write(half4(half3(color), half(srcColor4.a)), gid);
}
