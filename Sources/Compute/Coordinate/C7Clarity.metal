//
//  C7Clarity.metal
//  Harbeth
//
//  Created by mac on 2025/9/4.
//

#include <metal_stdlib>
using namespace metal;


/// 单 pass 清晰度滤镜 (Clarity)
/// - intensity: 清晰度强度
/// - radius: 局部对比增强半径
kernel void C7Clarity(
    texture2d<half, access::write> outputTexture [[texture(0)]],
    texture2d<half, access::sample> inputTexture  [[texture(1)]],
    constant float &intensity [[buffer(0)]],
    constant float &radius    [[buffer(1)]],
    uint2 gid [[thread_position_in_grid]]
) {
    uint width = inputTexture.get_width();
    uint height = inputTexture.get_height();
    if (gid.x >= width || gid.y >= height) return;

    // 归一化坐标
    float2 uv = float2(float(gid.x) / float(width), float(gid.y) / float(height));

    // 定义采样半径
    int r = max(int(radius), 1);
    float kernelSize = float((2*r+1)*(2*r+1));
    float3 sum = float3(0.0);

    constexpr sampler quadSampler(mag_filter::linear, min_filter::linear);

    // 局部均值 (盒式模糊)
    for (int dy = -r; dy <= r; dy++) {
        for (int dx = -r; dx <= r; dx++) {
            float2 offsetUV = uv + float2(float(dx)/float(width), float(dy)/float(height));
            offsetUV = clamp(offsetUV, float2(0.0), float2(1.0));
            half4 sampleColor = inputTexture.sample(quadSampler, offsetUV);
            sum += float3(sampleColor.rgb); // 显式取前三个通道
        }
    }
    float3 localMean = sum / kernelSize;

    // 原始像素
    half4 srcHalf = inputTexture.sample(quadSampler, uv);
    float3 src = float3(srcHalf.rgb);

    // 局部对比增强
    float3 detail = src - localMean;
    float3 outColor = src + detail * intensity;

    // clamp
    outColor = clamp(outColor, 0.0, 1.0);
    
    // 写回 half4
    outputTexture.write(half4(half3(outColor), srcHalf.a), gid);
}
