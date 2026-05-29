
#ifndef ShaderType_h
#define ShaderType_h

#define VertexBufferIndexData       0
#define VertexBufferIndexScale      1
#define FragmentTextureIndexTexture 0
#define FragmentSamplerIndexSampler 0

typedef struct
{
    simd_float4 position;
    simd_float3 color;
    simd_float2 textureCoordinate;
} VertexIn;

typedef struct
{
    float scale;
    float translation;
}Uniforms;


#endif /* ShaderType_h */
