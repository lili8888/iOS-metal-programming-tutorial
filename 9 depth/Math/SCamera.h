#import <Foundation/Foundation.h>
#import <simd/simd.h>

@interface SCamera : NSObject



+(matrix_float4x4) matrix_look_at_right_to_left_hand:(vector_float3) eye
                                              target:(vector_float3) target
                                                  up:(vector_float3) up;

+(simd_float4x4) perspective_fov:(float) viewAngle
                      aspectRatio:(float) aspectRatio
                        nearPlane:(float) nearPlane
                         farPlane:(float) farPlane;

@end
