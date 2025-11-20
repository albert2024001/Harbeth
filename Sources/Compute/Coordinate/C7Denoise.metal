
//
//  C7Denoise.metal
//  Harbeth
//
//  Created by mac on 2025/9/4.
//


#include <metal_stdlib>
using namespace metal;

kernel void C7Denoise(
    texture2d<half, access::write> outputTexture [[texture(0)]],
    texture2d<half, access::sample> inputTexture  [[texture(1)]],
    constant float &intensity [[buffer(0)]], // 0.0 ~ 1.0
    uint2 gid [[thread_position_in_grid]]
) {
    uint width = inputTexture.get_width();
    uint height = inputTexture.get_height();
    if (gid.x >= width || gid.y >= height) return;

    constexpr sampler quadSampler(mag_filter::linear, min_filter::linear);

    float2 uv = float2(float(gid.x)/float(width), float(gid.y)/float(height));

    // 增强版 5x5 高斯权重（未归一化，增强模糊效果）
    constexpr float w[25] = {
        0.5, 1.0, 1.5, 1.0, 0.5,
        1.0, 2.0, 3.0, 2.0, 1.0,
        1.5, 3.0, 5.0, 3.0, 1.5,
        1.0, 2.0, 3.0, 2.0, 1.0,
        0.5, 1.0, 1.5, 1.0, 0.5
    };

    float3 sum = float3(0.0);
    float totalWeight = 0.0;
    int idx = 0;

    for (int j = -2; j <= 2; j++) {
        for (int i = -2; i <= 2; i++) {
            float2 offsetUV = uv + float2(float(i)/float(width), float(j)/float(height));
            offsetUV = clamp(offsetUV, float2(0.0), float2(1.0));

            float4 sampleColor4 = float4(inputTexture.sample(quadSampler, offsetUV));
            float3 sampleColor = sampleColor4.xyz;
            sum += sampleColor * w[idx];
            totalWeight += w[idx];
            idx++;
        }
    }

    // 归一化模糊结果
    float3 blurred = sum / totalWeight;

    float4 srcColor4 = float4(inputTexture.sample(quadSampler, uv));

    // 混合原图和模糊结果，根据 intensity 调节
    // 增强去噪：略加权原图 - 让去噪更明显
    float blurIntensity = clamp(intensity * 2, 0.0, 1.0); // 放大系数
    float3 outColor = mix(srcColor4.xyz, blurred, blurIntensity);

    // clamp 防止溢出
    outColor = clamp(outColor, 0.0, 1.0);

    outputTexture.write(half4(half3(outColor), half(srcColor4.a)), gid);
}
