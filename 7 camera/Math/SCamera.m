//
//  SCamera.m
//  7 camera
//
//  Created by i on 2024/9/29.
//

#import "SCamera.h"

@implementation SCamera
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
