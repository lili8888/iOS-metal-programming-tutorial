
#import <Foundation/Foundation.h>
#import "Metal/Metal.h"
@import UIKit;
@interface Cube : NSObject



- (id <MTLDevice>)InitializeData;
- (void)drawData:(CAMetalLayer *)layer;

@end

