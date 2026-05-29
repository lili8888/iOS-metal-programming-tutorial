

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
    id <MTLBuffer>           _textureCoordinate;
    id <MTLTexture>          _texture;
    id <MTLSamplerState>     _samplerState;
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
    [self buildTexture];
    [self buildSamplerState];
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
    float height = 295 / [self bounds].size.height;
    float width = 725 / [self bounds].size.width;
    const float position[] =
    {
        -width,  height, 0, 1,    ////v0
        -width, -height, 0, 1,    ////v1
         width, -height, 0, 1,    ////v2
        
         width, -height, 0, 1,    ////v2
         width,  height, 0, 1,    ////v3
        -width,  height, 0, 1     ////v0
    };
    
    static const float color[] =
    {
        1,  0,  0, 1,   ////v0
        0,  1,  0, 1,   ////v1
        0,  0,  1, 1,   ////v2
        
        1,  0,  0, 1,   ////v2
        0,  1,  0, 1,   ////v3
        0,  0,  1, 1    ////v0
    };
    //int a = sizeof(simd_float4);
    _position = [_device newBufferWithLength:sizeof(position) options:MTLResourceCPUCacheModeDefaultCache];
    memcpy([_position contents], position, sizeof(position));
    _color = [_device newBufferWithBytes:color length:sizeof(color) options:MTLResourceCPUCacheModeDefaultCache];

    
}

- (void)buildTexture
{
    static const float texture[] =
    {
        0, 1,    ////v0
        0, 0,    ////v1
        1, 0,    ////v2
        
        1, 0,    ////v2
        1, 1,    ////v3
        0, 1     ////v0
    };
    _textureCoordinate = [_device newBufferWithBytes:texture length:sizeof(texture) options:MTLResourceCPUCacheModeDefaultCache];
    
    UIImage * image = [UIImage imageNamed:@"texture.png"];
    if(image == nil) return;
    
    MTLTextureDescriptor * textureDescriptor = [[MTLTextureDescriptor alloc]init];
    textureDescriptor.textureType = MTLTextureType2D;
    textureDescriptor.width = image.size.width * image.scale;
    textureDescriptor.height = image.size.height * image.scale;
    textureDescriptor.pixelFormat = MTLPixelFormatRGBA8Unorm;
    textureDescriptor.mipmapLevelCount = 1;
    
    _texture = [_device newTextureWithDescriptor:textureDescriptor];
    uint8_t * imageData = [self dataForImage:image];
    
    const int bytesPerPixel = 4;
    const int bytesPerRow = bytesPerPixel * image.size.width * image.scale;
    
    MTLRegion region = MTLRegionMake2D(0, 0, image.size.width * image.scale, image.size.height * image.scale);
    
    [_texture replaceRegion:region mipmapLevel:0 withBytes:imageData bytesPerRow:bytesPerRow];

}

- (uint8_t *)dataForImage:(UIImage *)image
{
    CGImageRef imageRef = image.CGImage;
    
    // Create a suitable bitmap context for extracting the bits of the image
    const NSUInteger width = CGImageGetWidth(imageRef);
    const NSUInteger height = CGImageGetHeight(imageRef);
    CGColorSpaceRef colorSpace = CGColorSpaceCreateDeviceRGB();
    uint8_t *rawData = (uint8_t *)calloc(height * width * 4, sizeof(uint8_t));
    const NSUInteger bytesPerPixel = 4;
    const NSUInteger bytesPerRow = bytesPerPixel * width;
    const NSUInteger bitsPerComponent = 8;
    CGContextRef context = CGBitmapContextCreate(rawData, width, height,
                                                 bitsPerComponent, bytesPerRow, colorSpace,
                                                 kCGImageAlphaNoneSkipLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(colorSpace);

    CGContextTranslateCTM(context, 0, height);
    CGContextScaleCTM(context, 1, -1); //obj
    
    CGRect imageRect = CGRectMake(0, 0, width, height);
    CGContextDrawImage(context, imageRect, imageRef);

    CGContextRelease(context);
    
    return rawData;
}

- (void)buildSamplerState
{
    MTLSamplerDescriptor * samplerDescriptor = [[MTLSamplerDescriptor alloc]init];
    samplerDescriptor.minFilter = MTLSamplerMinMagFilterNearest;
    samplerDescriptor.magFilter = MTLSamplerMinMagFilterLinear;
    samplerDescriptor.sAddressMode = MTLSamplerAddressModeClampToEdge;
    samplerDescriptor.tAddressMode = MTLSamplerAddressModeRepeat;
    
    _samplerState = [_device newSamplerStateWithDescriptor:samplerDescriptor];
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

    [renderEncoder setVertexBuffer:_position offset:0 atIndex:0];
    [renderEncoder setVertexBuffer:_color offset:0 atIndex:1];
    [renderEncoder setVertexBuffer:_textureCoordinate offset:0 atIndex:2];
    [renderEncoder setFragmentTexture:_texture atIndex:0];
    [renderEncoder setFragmentSamplerState:_samplerState atIndex:0];
    
    [renderEncoder setRenderPipelineState:_pipelineState];
    [renderEncoder drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:6];
    [renderEncoder endEncoding];
    [commandBuffer presentDrawable:currentDrawable];

    [commandBuffer commit];
    
    
}

@end
