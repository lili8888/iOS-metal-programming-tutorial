

#include <metal_stdlib>
using namespace metal;

struct VertexIn
{
    simd_float4 position[[attribute(0)]];
    simd_float3 color[[attribute(1)]];
    simd_float2 textureCoordinate[[attribute(2)]];
};
struct VertexOut
{
    float4 position[[position]];
    float3 color;
    float2 textureCoordinate;
};
vertex VertexOut vertexShader(VertexIn vert[[stage_in]],
                           uint vid[[vertex_id]])
{
    VertexOut vOut;
    vOut.position = vert.position;
    vOut.color = vert.color;
    vOut.textureCoordinate = vert.textureCoordinate;
    return vOut;
}

fragment float4 fragmentShader(VertexOut vert[[stage_in]],
                               texture2d<float> texture[[texture(0)]],
                               sampler s[[sampler(0)]])
{
    float4 color = texture.sample(s, vert.textureCoordinate);
    return color;
}

