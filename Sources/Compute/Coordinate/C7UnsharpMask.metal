//
//  C7UnsharpMask.metal
//  Harbeth
//
//  Created by mac on 2025/9/4.
//



#include <metal_stdlib>
using namespace metal;

/// 单 pass 非锐化遮罩滤镜（使用采样器）
/// - intensity: 锐化强度
/// - radius: 模糊半径
kernel void C7UnsharpMask(texture2d<half, access::write> outputTexture [[texture(0)]],
                          texture2d<half, access::sample> inputTexture  [[texture(1)]],
                          constant float &intensity [[buffer(0)]],
                          constant float &radius [[buffer(1)]],
                          uint2 gid [[thread_position_in_grid]]) {

    uint width = inputTexture.get_width();
    uint height = inputTexture.get_height();
    if (gid.x >= width || gid.y >= height) return;

    // 归一化纹理坐标
    float2 texCoord = float2(float(gid.x) / width, float(gid.y) / height);

    int r = max(int(radius), 0);
    int kernelSize = 2 * r + 1;
    float invKernelSize = 1.0 / float(kernelSize * kernelSize);

    // 二维盒式模糊求和
    float4 sum = float4(0.0);

    constexpr sampler quadSampler(mag_filter::linear, min_filter::linear);

    for (int dy = -r; dy <= r; ++dy) {
        for (int dx = -r; dx <= r; ++dx) {
            float2 offsetCoord = texCoord + float2(float(dx) / width, float(dy) / height);
            offsetCoord = clamp(offsetCoord, float2(0.0), float2(1.0));
            sum += float4(inputTexture.sample(quadSampler, offsetCoord));
        }
    }

    float4 blurred = sum * invKernelSize;

    // 原始像素
    float4 original = float4(inputTexture.sample(quadSampler, texCoord));
    blurred.a = original.a;

    // 锐化计算
    float4 detail = original - blurred;
    float4 result = original + intensity * (detail * 2);

    result = clamp(result, 0.0, 1.0);
    result.a = original.a;

    outputTexture.write(half4(result), gid);
}
