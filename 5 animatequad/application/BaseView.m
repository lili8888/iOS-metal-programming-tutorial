#import <Foundation/Foundation.h>
#import "BaseView.h"
#import "Metal/Metal.h"
#import "simd/simd.h"
#import "quad.h"


@implementation BaseView
Quad * quad;

+ (Class) layerClass
{
    return [CAMetalLayer class];
}

- (void)didMoveToWindow
{
    [super didMoveToWindow];
    CADisplayLink * displaylink = [CADisplayLink displayLinkWithTarget:self selector:@selector(drawData)];
    displaylink.preferredFramesPerSecond = 60;
    [displaylink addToRunLoop:[NSRunLoop currentRunLoop] forMode:NSRunLoopCommonModes];
    // Set the device for the layer so the layer can create drawable textures that can be rendered to
    // on this device.
    quad = [[Quad alloc]init];
    ((CAMetalLayer *)self.layer).device = [quad InitializeData];
    ((CAMetalLayer *)self.layer).pixelFormat = MTLPixelFormatRGBA8Unorm;
    
    CGSize size = self.bounds.size;
    size.width *= [UIScreen mainScreen].nativeScale;
    size.height *= [UIScreen mainScreen].nativeScale;
    ((CAMetalLayer *)self.layer).drawableSize = size;
}

- (void)drawData
{
    [quad drawData:(CAMetalLayer*) self.layer];
    
}

@end
