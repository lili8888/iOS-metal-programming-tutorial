

#import <Foundation/Foundation.h>
#import "BaseView.h"
#import "Metal/Metal.h"
#import "simd/simd.h"

@implementation BaseView
{
    id <MTLDevice>              _device;
    id <MTLCommandQueue>        _commandQueue;
    id <MTLRenderPipelineState> _pipelineState;
    
    // Render pass descriptor which creates a render command encoder to draw to the drawable
    // textures
    MTLRenderPassDescriptor *_drawableRenderDescriptor;
    id <MTLBuffer>           _position;
    id <MTLBuffer>           _color;

}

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
    
    _device = MTLCreateSystemDefaultDevice();
    // Set the device for the layer so the layer can create drawable textures that can be rendered to
    // on this device.
    ((CAMetalLayer *)self.layer).device = _device;
    ((CAMetalLayer *)self.layer).pixelFormat = MTLPixelFormatRGBA8Unorm;
    _commandQueue = [_device newCommandQueue];
    
    [self buildRenderPass];
    [self buildPipelineState];
    [self buildVertexBuffer];
    
}

- (void)buildRenderPass
{
    _drawableRenderDescriptor = [MTLRenderPassDescriptor new];
    _drawableRenderDescriptor.colorAttachments[0].loadAction = MTLLoadActionClear;
    //_drawableRenderDescriptor.colorAttachments[0].storeAction = MTLStoreActionStore;
    _drawableRenderDescriptor.colorAttachments[0].clearColor = MTLClearColorMake(0, 1, 1, 1);
    
}

- (void)buildVertexBuffer
{
    static const float position[] =
    {
        -1,  1, 0, 1,    ////A
        -1, -1, 0, 1,    ////B
         1, -1, 0, 1,    ////C
        
         1, -1, 0, 1,    ////C
         1,  1, 0, 1,    ////D
        -1,  1, 0, 1     ////A
    };
    
    static const float color[] =
    {
        1,  0,  0, 1,   ////A
        0,  1,  0, 1,   ////B
        0,  0,  1, 1,   ////C
        
        1,  0,  0, 1,   ////C
        0,  1,  0, 1,   ////D
        0,  0,  1, 1    ////A
    };
    

    _position = [_device newBufferWithLength:sizeof(position) options:MTLResourceCPUCacheModeDefaultCache];
    memcpy([_position contents], position, sizeof(position));
    _color = [_device newBufferWithBytes:color length:sizeof(color) options:MTLResourceCPUCacheModeDefaultCache];
    
    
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
    
    
    
    NSError *error;
    _pipelineState = [_device newRenderPipelineStateWithDescriptor:pipelineDescriptor
                                                             error:&error];
    if(!_pipelineState)
    {
        NSLog(@"ERROR: Failed aquiring pipeline state: %@", error);
        return;
    }
}

- (void)drawData
{
    // Create a new command buffer for each render pass to the current drawable.
    id <MTLCommandBuffer> commandBuffer = [_commandQueue commandBuffer];

    id<CAMetalDrawable> currentDrawable = [((CAMetalLayer *)self.layer) nextDrawable];
    
    // If the current drawable is nil, skip rendering this frame
    if(!currentDrawable)
    {
        return;
    }
    _drawableRenderDescriptor.colorAttachments[0].texture = currentDrawable.texture;
    
    id <MTLRenderCommandEncoder> renderEncoder =
        [commandBuffer renderCommandEncoderWithDescriptor:_drawableRenderDescriptor];

    [renderEncoder setRenderPipelineState:_pipelineState];
    [renderEncoder setVertexBuffer:_position offset:0 atIndex:0];
    [renderEncoder setVertexBuffer:_color offset:0 atIndex:1];
    
    [renderEncoder drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:6];
    [renderEncoder endEncoding];
    [commandBuffer presentDrawable:currentDrawable];

    [commandBuffer commit];
    
    
}

@end
