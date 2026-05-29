

#include <metal_stdlib>
using namespace metal;


struct VertexOut
{
    float4 position[[position]];
    float3 color;
    float2 textureCoordinate;
};
vertex VertexOut vertexShader(constant float4 * position[[buffer(0)]],
                           constant float3 * color[[buffer(1)]],
                           constant float2 * textureCoordinate[[buffer(2)]],
                           uint vid[[vertex_id]])
{
    VertexOut vOut;
    vOut.position = position[vid];
    vOut.color = color[vid];
    vOut.textureCoordinate = textureCoordinate[vid];
    return vOut;
}

fragment float4 fragmentShader(VertexOut vert[[stage_in]],
                               texture2d<float> texture[[texture(0)]],
                               sampler s[[sampler(0)]])
{
    float4 color = texture.sample(s, vert.textureCoordinate);
    return color;
}

