//
//  C7Highlights.metal
//  Harbeth
//
//  Created by mac on 2025/9/4.
//

#include <metal_stdlib>
using namespace metal;

float3 applyExposure(float3 color, float exposure) {
    return color * pow(2.0, exposure);
}

float3 applySaturation(float3 color, float saturation) {
    float lum = dot(color, float3(0.2126, 0.7152, 0.0722));
    return mix(float3(lum), color, saturation);
}

float3 applyWhiteBalance(float3 color, float temperature) {
    float t = (temperature - 5000.0) / 5000.0;
    float r = 1.0 + 0.1 * (-t);
    float b = 1.0 + 0.1 * (t);
    float3 wb = float3(r, 1.0, b);
    return saturate(color * wb);
}

kernel void C7Highlights(
    texture2d<half, access::write> outputTexture [[texture(0)]],
    texture2d<half, access::sample> inputTexture [[texture(1)]],
    constant float &intensity [[buffer(0)]], // -1.0 ~ 1.0
    uint2 gid [[thread_position_in_grid]]
) {
    uint width = inputTexture.get_width();
    uint height = inputTexture.get_height();
    if (gid.x >= width || gid.y >= height) return;

    constexpr sampler quadSampler(mag_filter::linear, min_filter::linear);
    float2 uv = float2(float(gid.x)/float(width), float(gid.y)/float(height));
    float4 srcColor4 = float4(inputTexture.sample(quadSampler, uv));
    float3 color = srcColor4.rgb;

    float3 adjusted = color;

    if (intensity >= 0.0) {
        // 高光增强
        float lum = dot(color, float3(0.2126, 0.7152, 0.0722));
        float mask = smoothstep(0.5, 1.0, lum);
        adjusted = color + mask * intensity * (1.0 - color);
    } else {
        float t = -intensity; // 0 ~ 1

        // ✅ 反推规则
        float saturationMin = 1.63;
        float exposureMin   = -0.506;
        float temperatureMin= 4879.866;

        float saturation = 1.0 + (saturationMin - 1.0) * t;
        float exposure   = 0.0 + (exposureMin - 0.0) * t;
        float temperature= 5000.0 + (temperatureMin - 5000.0) * t;

        adjusted = applyExposure(adjusted, exposure);
        adjusted = applyWhiteBalance(adjusted, temperature);
        adjusted = applySaturation(adjusted, saturation);
    }

    adjusted = clamp(adjusted, 0.0, 1.0);
    outputTexture.write(half4(half3(adjusted), half(srcColor4.a)), gid);
}
