//
//  C7Tint.metal
//  Harbeth
//
//  Created by mac on 2025/9/4.
//

#include <metal_stdlib>
using namespace metal;

/// 单 pass 色调调整
/// tint: -200 ~ 200，负值偏绿，正值偏红
kernel void C7Tint(
    texture2d<half, access::write> outputTexture [[texture(0)]],
    texture2d<half, access::sample> inputTexture  [[texture(1)]],
    constant float &tint [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    uint width = inputTexture.get_width();
    uint height = inputTexture.get_height();
    if (gid.x >= width || gid.y >= height) return;

    constexpr sampler quadSampler(mag_filter::linear, min_filter::linear);
    float2 uv = float2(float(gid.x)/float(width), float(gid.y)/float(height));
    float4 srcColor = float4(inputTexture.sample(quadSampler, uv));

    // RGB -> YIQ
    float3 yiq;
    yiq.x = dot(srcColor.rgb, float3(0.299, 0.587, 0.114));  // Y
    yiq.y = dot(srcColor.rgb, float3(0.596, -0.274, -0.322)); // I
    yiq.z = dot(srcColor.rgb, float3(0.212, -0.523, 0.311)); // Q

    // 调整色调
    yiq.z = clamp(yiq.z + tint * 0.0015, -0.5226, 0.5226);

    // YIQ -> RGB
    float3 rgb;
    rgb.r = yiq.x + 0.956*yiq.y + 0.621*yiq.z;
    rgb.g = yiq.x - 0.272*yiq.y - 0.647*yiq.z;
    rgb.b = yiq.x - 1.105*yiq.y + 1.702*yiq.z;

    rgb = clamp(rgb, 0.0, 1.0);

    outputTexture.write(half4(half3(rgb), half(srcColor.a)), gid);
}
