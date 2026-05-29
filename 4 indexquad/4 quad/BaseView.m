

#import <Foundation/Foundation.h>
#import "BaseView.h"
#import "Metal/Metal.h"
#import "simd/simd.h"

typedef struct
{
    simd_float4 position;
    simd_float3 color;
    simd_float2 textureCoordinate;
} VertexIn;

@implementation BaseView
{
    id <MTLDevice>              _device;
    id <MTLCommandQueue>        _commandQueue;
    id <MTLRenderPipelineState> _pipelineState;
    
    // Render pass descriptor which creates a render command encoder to draw to the drawable
    // textures
    MTLRenderPassDescriptor *_drawableRenderDescriptor;
    id <MTLBuffer>           _vertex;
    id <MTLBuffer>           _index;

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
    float height = .95;
    float width = .95;
    const VertexIn vertexData[] =
    {
        { .position = { -width,  height, 0, 1}, .color = { 1, 0, 0}, .textureCoordinate = { 0, 1}},    ////v0
        { .position = { -width, -height, 0, 1}, .color = { 0, 1, 0}, .textureCoordinate = { 0, 0}},    ////v1
        { .position = {  width, -height, 0, 1}, .color = { 0, 0, 1}, .textureCoordinate = { 1, 0}},    ////v2
        { .position = {  width,  height, 0, 1}, .color = { 0, 0, 1}, .textureCoordinate = { 1, 1}}    ////v3
    };
    static const uint16_t index[] =
    {
        0,1,2,
        2,3,0
    };
    //int a = sizeof(simd_float4);
    _vertex = [_device newBufferWithLength:sizeof(vertexData) options:MTLResourceCPUCacheModeDefaultCache];
    memcpy([_vertex contents], vertexData, sizeof(vertexData));
    
    _index = [_device newBufferWithBytes:index length:sizeof(index) options:MTLResourceCPUCacheModeDefaultCache];
    
}

- (void)buildTexture
{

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
    CGContextScaleCTM(context, 1, -1);
    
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

    MTLVertexDescriptor * vertexDescriptor = [[MTLVertexDescriptor alloc]init];
    vertexDescriptor.attributes[0].format = MTLVertexFormatFloat4;
    vertexDescriptor.attributes[0].bufferIndex = 0;
    vertexDescriptor.attributes[0].offset = 0;
    vertexDescriptor.attributes[1].format = MTLVertexFormatFloat3;
    vertexDescriptor.attributes[1].bufferIndex = 0;
    vertexDescriptor.attributes[1].offset = sizeof(simd_float4);
    vertexDescriptor.attributes[2].format = MTLVertexFormatFloat2;
    vertexDescriptor.attributes[2].bufferIndex = 0;
    vertexDescriptor.attributes[2].offset = sizeof(simd_float4) + sizeof(simd_float3);
    vertexDescriptor.layouts[0].stride = sizeof(VertexIn);
    vertexDescriptor.layouts[0].stepFunction = MTLVertexStepFunctionPerVertex;
    
    pipelineDescriptor.vertexDescriptor = vertexDescriptor;
    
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

    [renderEncoder setVertexBuffer:_vertex offset:0 atIndex:0];
    
    [renderEncoder setFragmentTexture:_texture atIndex:0];
    [renderEncoder setFragmentSamplerState:_samplerState atIndex:0];
    
    [renderEncoder setRenderPipelineState:_pipelineState];
    [renderEncoder drawIndexedPrimitives:MTLPrimitiveTypeTriangle indexCount:6 indexType:MTLIndexTypeUInt16 indexBuffer:_index indexBufferOffset:0];
    [renderEncoder endEncoding];
    [commandBuffer presentDrawable:currentDrawable];

    [commandBuffer commit];
    
    
}

@end
