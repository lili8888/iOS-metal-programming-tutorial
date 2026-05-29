
#ifndef ShaderType_h
#define ShaderType_h

#define VertexBufferIndexData       0
#define VertexBufferIndexScale      1
#define FragmentTextureIndexTexture 0
#define FragmentSamplerIndexSampler 0
#define FragmentBufferIndexMaterial 0
#define FragmentBufferIndexLightData 1

typedef struct
{
    simd_float4 clipSpacePosition;
    simd_float3 color;
    simd_float2 textureCoordinate;
    simd_float3 normal;
    simd_float4 worldSpacePosition;
    
} VertexIn;

typedef struct
{
    float scale;
    float translation;
} Uniforms;

////light
typedef struct
{
    simd_float3 ambient;
    simd_float3 diffuse;
    simd_float3 specular;   ////assume that the amount of light reflection is equal to the intensity of the incoming light
    float       shininess;
} Material;

typedef struct
{
    simd_float4 position;
    simd_float3 color;

    float       ambientIntensity;
    float       diffuseIntensity;
    float       specularIntensity;
} LightData;





#endif /* ShaderType_h */
