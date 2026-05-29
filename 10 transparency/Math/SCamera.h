#import <Foundation/Foundation.h>
#import <simd/simd.h>

@interface SCamera : NSObject



+(matrix_float4x4) matrix_look_at_right_to_left_hand:(simd_float3) eye
                                              target:(simd_float3) target
                                                  up:(simd_float3) up;

+(simd_float4x4) perspective_fov:(float) viewAngle
                      aspectRatio:(float) aspectRatio
                        nearPlane:(float) nearPlane
                         farPlane:(float) farPlane;

@end
