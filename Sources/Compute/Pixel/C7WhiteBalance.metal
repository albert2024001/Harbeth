//
//  C7WhiteBalance.metal
//  ATMetalBand
//
//  Created by Condy on 2022/2/15.
//

#include <metal_stdlib>
using namespace metal;

/// 增强版白平衡 (C7WhiteBalance)
/// intensity: 色温强度 [-200,200]，负值偏绿，正值偏红
/// temperature: 温度 4000~7000K

kernel void C7WhiteBalance(
    texture2d<half, access::write> outputTexture [[texture(0)]],
    texture2d<half, access::sample> inputTexture  [[texture(1)]],
    constant float &temperature [[buffer(0)]],
    constant float &tint        [[buffer(1)]],
    uint2 gid [[thread_position_in_grid]]
) {
    uint width = inputTexture.get_width();
    uint height = inputTexture.get_height();
    if (gid.x >= width || gid.y >= height) return;

    constexpr sampler quadSampler(mag_filter::linear, min_filter::linear);
    float4 srcColor = float4(inputTexture.sample(quadSampler, float2(float(gid.x)/float(width), float(gid.y)/float(height))));

    // RGB -> YIQ 变换
    float3 yiq;
    yiq.x = dot(srcColor.rgb, float3(0.299, 0.587, 0.114)); // Y
    yiq.y = dot(srcColor.rgb, float3(0.596, -0.274, -0.322)); // I
    yiq.z = dot(srcColor.rgb, float3(0.212, -0.523, 0.311)); // Q

    // Tint 调整 I/Q 分量
    yiq.z = clamp(yiq.z + tint * 0.001, -0.5226, 0.5226);

    // YIQ -> RGB
    float3 rgb;
    rgb.r = yiq.x + 0.956*yiq.y + 0.621*yiq.z;
    rgb.g = yiq.x - 0.272*yiq.y - 0.647*yiq.z;
    rgb.b = yiq.x - 1.105*yiq.y + 1.702*yiq.z;

    // 温度调整
    float tFactor = (temperature - 5000.0) / 1000.0; // 放大温度差异
    tFactor = clamp(tFactor, -2.0, 2.0);           // 限制防止过度
    float3 warm = float3(0.93, 0.54, 0.0);
    rgb.r = rgb.r < 0.5 ? (2.0*rgb.r*warm.r) : (1.0 - 2.0*(1.0 - rgb.r)*(1.0 - warm.r));
    rgb.g = rgb.g < 0.5 ? (2.0*rgb.g*warm.g) : (1.0 - 2.0*(1.0 - rgb.g)*(1.0 - warm.g));
    rgb.b = rgb.b < 0.5 ? (2.0*rgb.b*warm.b) : (1.0 - 2.0*(1.0 - rgb.b)*(1.0 - warm.b));

    // 与原色混合，根据 tFactor 控制强度
    rgb = mix(float3(srcColor.rgb), rgb, tFactor);

    // Clamp
    rgb = clamp(rgb, 0.0, 1.0);

    // 写回
    outputTexture.write(half4(half3(rgb), half(srcColor.a)), gid);
}
