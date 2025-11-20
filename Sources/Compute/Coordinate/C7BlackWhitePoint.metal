//
//  C7BlackWhitePoint.metal
//  Harbeth
//
//  Created by mac on 2025/9/4.
//

#include <metal_stdlib>
using namespace metal;


/// 单独黑点调整
/// blackPoint: 黑点强度 -1 ~ 1
kernel void C7BlackWhitePoint(
    texture2d<half, access::write> outputTexture [[texture(0)]],
    texture2d<half, access::sample> inputTexture  [[texture(1)]],
    constant float &blackPoint [[buffer(0)]], // -1 ~ 1
    uint2 gid [[thread_position_in_grid]]
) {
    uint width = inputTexture.get_width();
    uint height = inputTexture.get_height();
    if (gid.x >= width || gid.y >= height) return;

    constexpr sampler quadSampler(mag_filter::linear, min_filter::linear);
    float2 uv = float2(float(gid.x)/float(width), float(gid.y)/float(height));

    float4 srcColor4 = float4(inputTexture.sample(quadSampler, uv));
    float3 color = srcColor4.xyz;

    // 将 blackPoint 映射到 0~1 内的调整值
    float bp = clamp(blackPoint, -1.0, 1.0);
    if (bp > 0.0) {
        // 加深阴影
        color = (color - 0.0) / max(1.0 - 0.0, 1e-6); // normalize 0~1
        color = mix(color, pow(color, 1.0 + bp), bp); // 对暗部应用曲线
    } else if (bp < 0.0) {
        // 抬亮阴影
        color = mix(color, sqrt(color), -bp);
    }

    color = clamp(color, 0.0, 1.0);
    outputTexture.write(half4(half3(color), half(srcColor4.a)), gid);
}
