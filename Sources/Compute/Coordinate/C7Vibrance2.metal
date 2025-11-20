//
//  C7Vibrance.metal
//  Harbeth
//
//  Created by mac on 2025/9/4.
//
#include <metal_stdlib>
using namespace metal;

// 简单曝光
float3 applyExposure2(float3 color, float exposure) {
    return color * pow(2.0, exposure);
}

// 饱和度
float3 applySaturation2(float3 color, float saturation) {
    float lum = dot(color, float3(0.2126, 0.7152, 0.0722));
    return mix(float3(lum), color, saturation);
}

// 鲜明度
float3 applyVibrance2(float3 color, float vibrance) {
    float lum = dot(color, float3(0.3, 0.59, 0.11));
    float sat = length(color - float3(lum));
    float factor = 1.0 + vibrance * (1.0 - sat);
    return mix(float3(lum), color, factor);
}

// 清晰度（局部对比度）
float3 applyClarity2(float3 color, float clarity) {
    return mix(color, saturate(color * (1.0 + clarity)), 0.5);
}

// 黑点（压暗暗部）
float3 applyBlackPoint2(float3 color, float strength) {
    return pow(color, float3(1.0 + strength));
}

kernel void C7Vibrance2(
    texture2d<half, access::write> outputTexture [[texture(0)]],
    texture2d<half, access::sample> inputTexture  [[texture(1)]],
    constant float &intensity [[buffer(0)]],
    uint2 gid [[thread_position_in_grid]]
) {
    uint width = inputTexture.get_width();
    uint height = inputTexture.get_height();
    if (gid.x >= width || gid.y >= height) return;

    constexpr sampler quadSampler(mag_filter::linear, min_filter::linear);
    float2 uv = float2(float(gid.x)/float(width), float(gid.y)/float(height));
    float4 srcColor4 = float4(inputTexture.sample(quadSampler, uv));
    float3 color = srcColor4.rgb;

    float3 outColor = color;
    float t = abs(intensity);

    if (intensity > 0.0) {
        // 正向滤镜组合
        float saturation = mix(1.0, 0.858, t);
        float exposure   = mix(0.0, 0.281, t);
        float clarity    = mix(0.0, 0.554, t);
        float vibrance   = mix(0.0, 0.519, t);

        outColor = applyExposure2(outColor, exposure);
        outColor = applySaturation2(outColor, saturation);
        outColor = applyVibrance2(outColor, vibrance);
        outColor = applyClarity2(outColor, clarity);

    } else if (intensity < 0.0) {
        // 负向滤镜组合
        float vibrance   = mix(0.0, -0.452, t);
        float blackPoint = t; // 线性映射 0~1

        outColor = applyVibrance2(outColor, vibrance);
        outColor = applyBlackPoint2(outColor, blackPoint);
    }

    // Clamp
    outColor = clamp(outColor, 0.0, 1.0);

    // 写回 half4
    outputTexture.write(half4(float4(outColor, srcColor4.a)), gid);
}


