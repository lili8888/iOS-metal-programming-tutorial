#import <Foundation/Foundation.h>
#import <simd/simd.h>

@interface SCamera : NSObject




+(simd_float4x4) perspective_fov:(float) viewAngle
                      aspectRatio:(float) aspectRatio
                        nearPlane:(float) nearPlane
                         farPlane:(float) farPlane;

@end
