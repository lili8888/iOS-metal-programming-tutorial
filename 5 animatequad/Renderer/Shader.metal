

#include <metal_stdlib>
using namespace metal;
#include "ShaderType.h"

struct VertexOut
{
    float4 position[[position]];
    float3 color;
    float2 textureCoordinate;
};
vertex VertexOut vertexShader(constant VertexIn * vert[[buffer(VertexBufferIndexData)]],
                              constant Uniforms& uniforms[[buffer(VertexBufferIndexScale)]],
                              uint vid[[vertex_id]])
{
    VertexOut vOut;
    vOut.position.xy = vert[vid].position.xy * uniforms.scale;
    vOut.position.xy += uniforms.translation;
    vOut.position.z = 0;
    vOut.position.w = 1;
    vOut.color = vert[vid].color;
    vOut.textureCoordinate = vert[vid].textureCoordinate;
    return vOut;
}

fragment float4 fragmentShader(VertexOut vert[[stage_in]],
                               texture2d<float> texture[[texture(FragmentTextureIndexTexture)]],
                               sampler s[[sampler(FragmentSamplerIndexSampler)]])
{
    float4 color = texture.sample(s, vert.textureCoordinate);
    return color;
}

