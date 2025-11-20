//
//  C7Vignette2.metal
//  Harbeth
//
//  Created by mac on 2025/9/4.
//



 #include <metal_stdlib>
using namespace metal;



kernel void C7Vignette2(texture2d<half, access::write> outputTexture [[texture(0)]],
                       texture2d<half, access::sample> inputTexture  [[texture(1)]],
                       constant float &intensity [[buffer(0)]],
                       constant float &radius    [[buffer(1)]],
                       constant float &softness  [[buffer(2)]],
                       uint2 gid [[thread_position_in_grid]]) {

    float3 kDefaultTint2 = float3(0.0, 0.0, 0.0);
    
    uint width = inputTexture.get_width();
    uint height = inputTexture.get_height();
    if (gid.x >= width || gid.y >= height) return;

    float2 uv = float2(float(gid.x) / float(width), float(gid.y) / float(height));
    float2 center = float2(0.5, 0.5);
    float2 diff = uv - center;
    float dist = length(diff);

    float edge0 = radius;
    float edge1 = radius + max(softness, 1e-6);
    float vignetteFactor = smoothstep(edge0, edge1, dist);

    constexpr sampler quadSampler(mag_filter::linear, min_filter::linear);
    float4 src = float4(inputTexture.sample(quadSampler, uv));

    float darkFactor = mix(1.0, max(0.0, 1.0 - intensity), vignetteFactor);
    float tintStrength = clamp(intensity * vignetteFactor, 0.0, 1.0);

    float3 darkened = src.rgb * darkFactor;
    float3 tinted = mix(darkened, darkened * kDefaultTint2, tintStrength);

    float4 outColor = float4(tinted, src.a);
    outputTexture.write(half4(outColor), gid);
}
