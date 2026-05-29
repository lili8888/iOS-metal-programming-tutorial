
#import <Foundation/Foundation.h>
#import "Metal/Metal.h"
@import UIKit;
@interface Quad : NSObject



- (id <MTLDevice>)InitializeData;
- (void)drawData:(CAMetalLayer *)layer;

@end

