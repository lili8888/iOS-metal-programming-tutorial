

#include <metal_stdlib>
using namespace metal;
#include "ShaderType.h"

struct VertexOut
{
    float4 position[[position]];
    float3 color;
    float2 textureCoordinate;
    float3 normal;
    float4 worldSpacePosition;
};
vertex VertexOut vertexShader(constant VertexIn * vert[[buffer(VertexBufferIndexData)]],
                              constant Uniforms& uniforms[[buffer(VertexBufferIndexScale)]],
                              constant SCameraData& cameraData[[buffer(VertexBufferIndexCamera)]],
                              uint vid[[vertex_id]])
{
    VertexOut vOut;
    float4 position = float4(vert[vid].localSpacePosition.xyz,1.0);
    float4x4 wvpMatrix = cameraData.projectionMatrix * cameraData.viewMatrix * cameraData.worldMatrix;
    vOut.position  = wvpMatrix * position;//* uniforms.scale;
    //vOut.position.xy += uniforms.translation;
    
    vOut.color = vert[vid].color;
    vOut.textureCoordinate = vert[vid].textureCoordinate;
    vOut.normal = vert[vid].normal;
    vOut.worldSpacePosition = vert[vid].worldSpacePosition;
    return vOut;
}

fragment float4 fragmentShader(VertexOut vert[[stage_in]],
                               texture2d<float> texture[[texture(FragmentTextureIndexTexture)]],
                               sampler s[[sampler(FragmentSamplerIndexSampler)]],
                               constant Material & material[[buffer(FragmentBufferIndexMaterial)]],
                               constant LightData & lightData[[buffer(FragmentBufferIndexLightData)]])
{
    float4 color = texture.sample(s, vert.textureCoordinate);
        if(color.a < .5)
        {
            color.a = .25;
            color.b = .5;
        }
    float3 ambientLight = lightData.color * lightData.ambientIntensity;
    float3 ambientColor = clamp(material.ambient * ambientLight, 0, 1);
    
    float3 diffuseColor = float3(0);
    float3 unitNormal = normalize(vert.normal);
    float3 unitToLightVector = normalize((lightData.position - vert.worldSpacePosition).xyz);
    float  nDotL = max(dot(unitNormal, unitToLightVector),0.0);
    float3 diffuseLight = lightData.color * lightData.diffuseIntensity;
    diffuseColor = clamp(material.diffuse * nDotL * diffuseLight,0.0,1.0);
    
    float3 specularColor = 0;
    float3 unitToCameraVector = normalize(-vert.worldSpacePosition.xyz);
    float3 unitReflectionVector = normalize(reflect(-unitToLightVector, unitNormal));
    float rDotV = max(dot(unitReflectionVector, unitToCameraVector),0.0);
    //rDotV = max(dot(unitReflectionVector, normalize((unitToCameraVector + unitToLightVector) / 2) ),0.0);
    float3 specularLight = lightData.color * lightData.specularIntensity;
    float specularExp = pow(rDotV, material.shininess);
    specularColor = clamp(material.specular * specularExp * specularLight , 0.0, 1.0);
    
    float3 phoneLight = ambientColor + diffuseColor + specularColor;
    color *= float4(phoneLight,1);
    return color;
}

