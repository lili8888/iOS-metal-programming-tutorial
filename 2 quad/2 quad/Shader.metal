

//#include <metal_stdlib>
//using namespace metal;


struct VertexOut
{
    float4 position[[position]];
    float3 color;
};
vertex VertexOut vertexShader(constant float4 * position[[buffer(0)]],
                           constant float3 * color[[buffer(1)]],
                           uint vid[[vertex_id]])
{
    VertexOut vOut;
    vOut.position = position[vid];
    vOut.color = color[vid];
 
    return vOut;
}

fragment float4 fragmentShader(VertexOut vert[[stage_in]])
{
    return float4(vert.color,1);
}

