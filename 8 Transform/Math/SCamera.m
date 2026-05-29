//
//  SCamera.m
//  7 camera
//
//  Created by i on 2024/9/29.
//

#import "SCamera.h"

@implementation SCamera
+(matrix_float4x4) matrix_look_at_right_to_left_hand:(vector_float3) eye
                                              target:(vector_float3) target
                                                  up:(vector_float3) up
{
    vector_float3 z = vector_normalize(target - eye);
    vector_float3 x = -vector_normalize(vector_cross(up, z));
    vector_float3 y = -vector_cross(z, x);
    vector_float3 t = (vector_float3){-vector_dot(x, eye), -vector_dot(y, eye), -vector_dot(z, eye)};

    return simd_matrix((simd_float4){x.x, y.x, z.x, 0},
                       (simd_float4){x.y, y.y, z.y, 0},
                       (simd_float4){x.z, y.z, z.z, 0},
                       (simd_float4){t.x, t.y, t.z, 1} );
}

+(simd_float4x4) perspective_fov:(float) viewAngle
                      aspectRatio:(float) aspectRatio
                        nearPlane:(float) nearPlane
                         farPlane:(float) farPlane
{
    float yScale = 1.0f/ tanf(viewAngle / 2);
    float xScale = yScale / aspectRatio;
    float zScale = farPlane / (farPlane - nearPlane);
    
    simd_float4 P;
    simd_float4 Q;
    simd_float4 R;
    simd_float4 S;
    
    P.x = xScale;
    P.y = 0.0f;
    P.z = 0.0f;
    P.w = 0.0f;
    
    Q.x = 0.0f;
    Q.y = yScale;
    Q.z = 0.0f;
    Q.w = 0.0f;
    
    R.x = 0.0f;
    R.y = 0.0f;
    R.z = zScale;
    R.w = 1.0f;
    
    S.x =  0.0f;
    S.y =  0.0f;
    S.z = -nearPlane * zScale;
    S.w =  0.0f;
    
    return simd_matrix(P, Q, R, S);
}
@end
