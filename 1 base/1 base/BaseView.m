

#import <Foundation/Foundation.h>
#import "BaseView.h"
#import "Metal/Metal.h"
@implementation BaseView
{
    id <MTLDevice>              _device;
    id <MTLCommandQueue>        _commandQueue;
    id <MTLRenderPipelineState> _pipelineState;
    
    // Render pass descriptor which creates a render command encoder to draw to the drawable
    // textures
    MTLRenderPassDescriptor *_renderPassDescriptor;

}

+ (Class) layerClass
{
    return [CAMetalLayer class];
}

- (void)didMoveToWindow
{
    [super didMoveToWindow];
    CADisplayLink * displayLink = [CADisplayLink displayLinkWithTarget:self selector:@selector(drawScene)];
    displayLink.preferredFramesPerSecond = 60;
    [displayLink addToRunLoop:[NSRunLoop currentRunLoop] forMode:NSRunLoopCommonModes];
    
    _device = MTLCreateSystemDefaultDevice();
    // Set the device for the layer so the layer can create drawable textures that can be rendered to
    // on this device.
    ((CAMetalLayer *)self.layer).device = _device;
    ((CAMetalLayer *)self.layer).pixelFormat = MTLPixelFormatRGBA8Unorm;
    _commandQueue = [_device newCommandQueue];
    
    [self buildRenderPass];
    [self buildPipelineState];

}

- (void)buildRenderPass
{
    _renderPassDescriptor = [MTLRenderPassDescriptor new];
    _renderPassDescriptor.colorAttachments[0].loadAction = MTLLoadActionClear;
    _renderPassDescriptor.colorAttachments[0].storeAction = MTLStoreActionStore;
    _renderPassDescriptor.colorAttachments[0].clearColor = MTLClearColorMake(0, 1, 1, 1);
    
}

- (void)buildPipelineState
{

    id<MTLLibrary> shaderLib = [_device newDefaultLibrary];
    if(!shaderLib)
    {
        NSLog(@" ERROR: Couldnt create a default shader library");
        // assert here because if the shader libary isn't loading, nothing good will happen
        return;
    }
    
    id <MTLFunction> vertexProgram = [shaderLib newFunctionWithName:@"vertexShader"];
    if(!vertexProgram)
    {
        NSLog(@">> ERROR: Couldn't load vertex function from default library");
        return;
    }
    
    id <MTLFunction> fragmentProgram = [shaderLib newFunctionWithName:@"fragmentShader"];
    if(!fragmentProgram)
    {
        NSLog(@" ERROR: Couldn't load fragment function from default library");
        return;
    }
    
    // Create a pipeline state descriptor to create a compiled pipeline state object
    MTLRenderPipelineDescriptor *pipelineDescriptor = [[MTLRenderPipelineDescriptor alloc] init];
    
    pipelineDescriptor.label                           = @"MyPipeline";
    pipelineDescriptor.vertexFunction                  = vertexProgram;
    pipelineDescriptor.fragmentFunction                = fragmentProgram;
    pipelineDescriptor.colorAttachments[0].pixelFormat = MTLPixelFormatRGBA8Unorm;
    pipelineDescriptor.rasterizationEnabled = NO;
    
    
    NSError *error;
    _pipelineState = [_device newRenderPipelineStateWithDescriptor:pipelineDescriptor
                                                             error:&error];
    if(!_pipelineState)
    {
        NSLog(@"ERROR: Failed aquiring pipeline state: %@", error);
        return;
    }
}

- (void)drawScene
{
    // Create a new command buffer for each render pass to the current drawable.
    id <MTLCommandBuffer> commandBuffer = [_commandQueue commandBuffer];

    id<CAMetalDrawable> currentDrawable = [((CAMetalLayer *)self.layer) nextDrawable];

    // If the current drawable is nil, skip rendering this frame
    if(!currentDrawable)
    {
        return;
    }
    _renderPassDescriptor.colorAttachments[0].texture = currentDrawable.texture;
    
    id <MTLRenderCommandEncoder> renderEncoder =
        [commandBuffer renderCommandEncoderWithDescriptor:_renderPassDescriptor];


    [renderEncoder setRenderPipelineState:_pipelineState];
    [renderEncoder endEncoding];
    [commandBuffer presentDrawable:currentDrawable];

    [commandBuffer commit];
    
    
}

@end
