#import "Cube.h"
#import "Metal/Metal.h"
#import "simd/simd.h"
#import "ShaderType.h"
@import UIKit;

#import "SCamera.h"


@implementation Cube
{
    id <MTLDevice>              _device;
    id <MTLCommandQueue>        _commandQueue;
    id <MTLRenderPipelineState> _pipelineState;
    id <MTLDepthStencilState>   _depthStencilState;
    // Render pass descriptor which creates a render command encoder to draw to the drawable
    // textures
    MTLRenderPassDescriptor *_drawableRenderDescriptor;
    id <MTLBuffer>           _vertex;
    id <MTLBuffer>           _index;
    
    id <MTLTexture>          _texture;
    id <MTLSamplerState>     _samplerState;
    id <MTLTexture>          _depthTexture;
    
    Material material;
    LightData lightData;
    
    float aspectRatio;
    id <MTLBuffer>           _uniforms;
    id <MTLBuffer>           _cameraData;
}

- (id <MTLDevice>)InitializeData
{
    _device = MTLCreateSystemDefaultDevice();
    _commandQueue = [_device newCommandQueue];
    [self buildVertexBuffer];
    [self buildCameraData];
    [self buildDepthTexture];
    [self buildRenderPass];
    [self buildPipelineState];
    [self buildTexture];
    
    [self buildSamplerState];
    [self buildLight];
    return _device;
}

- (void)buildRenderPass
{
    _drawableRenderDescriptor = [MTLRenderPassDescriptor new];
    _drawableRenderDescriptor.colorAttachments[0].loadAction = MTLLoadActionClear;
    //_drawableRenderDescriptor.colorAttachments[0].storeAction = MTLStoreActionStore;
    _drawableRenderDescriptor.colorAttachments[0].clearColor = MTLClearColorMake(0, 1, 1, 1);
    
    _drawableRenderDescriptor.depthAttachment.texture = _depthTexture;
    _drawableRenderDescriptor.depthAttachment.clearDepth = 1.0;
    _drawableRenderDescriptor.depthAttachment.loadAction = MTLLoadActionClear;
    _drawableRenderDescriptor.depthAttachment.storeAction = MTLStoreActionDontCare;

}

- (void)buildVertexBuffer
{
    float height = [UIScreen mainScreen].bounds.size.width * .25 * 295 / 725;
    float width = .5 * [UIScreen mainScreen].bounds.size.width / 2;
    float z = height;
    aspectRatio = [UIScreen mainScreen].bounds.size.width / [UIScreen mainScreen].bounds.size.height;
    const VertexIn vertexData[] =
    {
        { .localSpacePosition = { -width,  height, z, 1}, .color = { 1, 0, 0}, .textureCoordinate = { 0, 0}, .normal = {0, 0, 1}, .worldSpacePosition = {-725 / 2, 295 / 2, 0, 1} },  ////v0
        { .localSpacePosition = { -width, -height, z, 1}, .color = { 0, 1, 0}, .textureCoordinate = { 0, 1}, .normal = {0, 0, 1}, .worldSpacePosition = {-725 / 2, -295 / 2, 0, 1} },    ////v1
        { .localSpacePosition = {  width, -height, z, 1}, .color = { 0, 0, 1}, .textureCoordinate = { 1, 1}, .normal = {0, 0, 1}, .worldSpacePosition = {725 / 2, -295 / 2, 0, 1} },    ////v2
        { .localSpacePosition = {  width,  height, z, 1}, .color = { 0, 0, 1}, .textureCoordinate = { 1, 0}, .normal = {0, 0, 1}, .worldSpacePosition = {725 / 2, 295 / 2, 0, 1} },    ////v3
        
        { .localSpacePosition = { -width,  height, -z, 1}, .color = { 1, 0, 0}, .textureCoordinate = { 0, 0}, .normal = {0, 0, 1}, .worldSpacePosition = {-725 / 2, 295 / 2, 0, 1} },  ////v4
        { .localSpacePosition = { -width, -height, -z, 1}, .color = { 0, 1, 0}, .textureCoordinate = { 1, 0}, .normal = {0, 0, 1}, .worldSpacePosition = {-725 / 2, -295 / 2, 0, 1} },    ////v5
        { .localSpacePosition = {  width, -height, -z, 1}, .color = { 0, 0, 1}, .textureCoordinate = { 1, 6}, .normal = {0, 0, 1}, .worldSpacePosition = {725 / 2, -295 / 2, 0, 1} },    ////v6
        { .localSpacePosition = {  width,  height, -z, 1}, .color = { 0, 0, 1}, .textureCoordinate = { 0, 6}, .normal = {0, 0, 1}, .worldSpacePosition = {725 / 2, 295 / 2, 0, 1} },    ////v7
        
        { .localSpacePosition = { -width,  height, -z, 1}, .color = { 1, 0, 0}, .textureCoordinate = { 0, 0}, .normal = {0, 0, 1}, .worldSpacePosition = {-725 / 2, 295 / 2, 0, 1} },  ////v4
        { .localSpacePosition = { -width, -height, -z, 1}, .color = { 0, 1, 0}, .textureCoordinate = { 4.0 * 295 / 725.0, 0}, .normal = {0, 0, 1}, .worldSpacePosition = {-725 / 2, -295 / 2, 0, 1} },    ////v5
        { .localSpacePosition = { -width, -height, z, 1}, .color = { 0, 1, 0}, .textureCoordinate = { 4.0 * 295 / 725.0, 4}, .normal = {0, 0, 1}, .worldSpacePosition = {-725 / 2, -295 / 2, 0, 1} },    ////v1
        { .localSpacePosition = { -width,  height, z, 1}, .color = { 1, 0, 0}, .textureCoordinate = { 0, 4}, .normal = {0, 0, 1}, .worldSpacePosition = {-725 / 2, 295 / 2, 0, 1} },  ////v0
        
        { .localSpacePosition = {  width,  height, -z, 1}, .color = { 0, 0, 1}, .textureCoordinate = { 0, 0}, .normal = {0, 0, 1}, .worldSpacePosition = {725 / 2, 295 / 2, 0, 1} },    ////v7
        { .localSpacePosition = {  width,  height, z, 1}, .color = { 0, 0, 1}, .textureCoordinate = { 0, 5}, .normal = {0, 0, 1}, .worldSpacePosition = {725 / 2, 295 / 2, 0, 1} },    ////v3
        { .localSpacePosition = {  width, -height, z, 1}, .color = { 0, 0, 1}, .textureCoordinate = { 5.0 * 295 / 725.0, 5}, .normal = {0, 0, 1}, .worldSpacePosition = {725 / 2, -295 / 2, 0, 1} },    ////v2
        { .localSpacePosition = {  width, -height, -z, 1}, .color = { 0, 0, 1}, .textureCoordinate = { 5.0 * 295 / 725.0, 0}, .normal = {0, 0, 1}, .worldSpacePosition = {725 / 2, -295 / 2, 0, 1} },    ////v6
        
        { .localSpacePosition = { -width,  height, -z, 1}, .color = { 1, 0, 0}, .textureCoordinate = { 0, 0}, .normal = {0, 0, 1}, .worldSpacePosition = {-725 / 2, 295 / 2, 0, 1} },  ////v4
        { .localSpacePosition = { -width,  height, z, 1}, .color = { 1, 0, 0}, .textureCoordinate = { 0, 2}, .normal = {0, 0, 1}, .worldSpacePosition = {-725 / 2, 295 / 2, 0, 1} },  ////v0
        { .localSpacePosition = {  width,  height, z, 1}, .color = { 0, 0, 1}, .textureCoordinate = { 2, 2}, .normal = {0, 0, 1}, .worldSpacePosition = {725 / 2, 295 / 2, 0, 1} },    ////v3
        { .localSpacePosition = {  width,  height, -z, 1}, .color = { 0, 0, 1}, .textureCoordinate = { 2, 0}, .normal = {0, 0, 1}, .worldSpacePosition = {725 / 2, 295 / 2, 0, 1} },    ////v7
        
        { .localSpacePosition = { -width, -height, -z, 1}, .color = { 0, 1, 0}, .textureCoordinate = { 0, 0}, .normal = {0, 0, 1}, .worldSpacePosition = {-725 / 2, -295 / 2, 0, 1} },    ////v5
        { .localSpacePosition = { -width, -height, z, 1}, .color = { 0, 1, 0}, .textureCoordinate = { 0, 3}, .normal = {0, 0, 1}, .worldSpacePosition = {-725 / 2, -295 / 2, 0, 1} },    ////v1
        { .localSpacePosition = {  width, -height, z, 1}, .color = { 0, 0, 1}, .textureCoordinate = { 3, 3}, .normal = {0, 0, 1}, .worldSpacePosition = {725 / 2, -295 / 2, 0, 1} },    ////v2
        { .localSpacePosition = {  width, -height, -z, 1}, .color = { 0, 0, 1}, .textureCoordinate = { 3, 0}, .normal = {0, 0, 1}, .worldSpacePosition = {725 / 2, -295 / 2, 0, 1} }    ////v6
        
    };
    const uint16_t index[] =
    {
        0,1,2,
        2,3,0,
        
        4,7,6,
        6,5,4,
        
        8,9,10,
        10,11,8,
        
        12,13,14,
        14,15,12,
        
        16,17,18,
        18,19,16,
        
        20,23,22,
        22,21,20
    };
    //int a = sizeof(simd_float4);
    _vertex = [_device newBufferWithLength:sizeof(vertexData) options:MTLResourceCPUCacheModeDefaultCache];
    memcpy([_vertex contents], vertexData, sizeof(vertexData));
    
    _index = [_device newBufferWithBytes:index length:sizeof(index) options:MTLResourceCPUCacheModeDefaultCache];
    
    _uniforms = [_device newBufferWithLength:sizeof(Uniforms) options:MTLResourceCPUCacheModeDefaultCache];
    
}

-(void)buildCameraData
{
    simd_float3 cubeposition = (simd_float3){0,0,-100};
    matrix_float4x4 worldMatrix = {
        .columns[0] = { 1, 0.0f, 0.0f, 0.0f },
        .columns[1] = { 0.0f, 1, 0.0f, 0.0f },
        .columns[2] = { 0.0f, 0.0f, 1, 0.0f },
        .columns[3] = { cubeposition.x, cubeposition.y, cubeposition.z, 1.0f }
    };
    _cameraData = [_device newBufferWithLength:sizeof(SCameraData) options:MTLResourceCPUCacheModeDefaultCache];
    SCameraData* p = _cameraData.contents;
    p->worldMatrix = worldMatrix;
    float width = .5 * [UIScreen mainScreen].bounds.size.width / 1.5;
    simd_float3 eye = cubeposition + (simd_float3){width,width,-width} ;
    p->viewMatrix = [SCamera matrix_look_at_right_to_left_hand: eye
                                        target: cubeposition
                                            up:(vector_float3){0,1,0}];
    p->projectionMatrix = [SCamera perspective_fov:3.1415926 / 2 aspectRatio:aspectRatio nearPlane:1 farPlane:5000];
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

-(void)buildDepthTexture
{
    CGSize size = [UIScreen mainScreen].bounds.size;
    size.width *= [UIScreen mainScreen].nativeScale;
    size.height *= [UIScreen mainScreen].nativeScale;
    
    MTLTextureDescriptor *desc = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatDepth32Float width:size.width height:size.height mipmapped:NO];
    desc.usage = MTLTextureUsageRenderTarget;
    desc.storageMode = MTLStorageModePrivate;
    
    _depthTexture = [_device newTextureWithDescriptor:desc];

    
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
                                                 kCGImageAlphaPremultipliedLast | kCGBitmapByteOrder32Big);
    CGColorSpaceRelease(colorSpace);

    //CGContextTranslateCTM(context, 0, height);
    //CGContextScaleCTM(context, 1, -1);
    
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
    //depth
    pipelineDescriptor.depthAttachmentPixelFormat = MTLPixelFormatDepth32Float;
    MTLDepthStencilDescriptor *depthStencilDescriptor = [MTLDepthStencilDescriptor new];
    depthStencilDescriptor.depthCompareFunction = MTLCompareFunctionLess;
    depthStencilDescriptor.depthWriteEnabled = YES;
    _depthStencilState = [_device newDepthStencilStateWithDescriptor:depthStencilDescriptor];

    //blendingEnabled
    {
        pipelineDescriptor.colorAttachments[0].blendingEnabled = YES;
        pipelineDescriptor.colorAttachments[0].rgbBlendOperation = MTLBlendOperationAdd;
        pipelineDescriptor.colorAttachments[0].alphaBlendOperation = MTLBlendOperationAdd;

        pipelineDescriptor.colorAttachments[0].sourceRGBBlendFactor = MTLBlendFactorSourceAlpha;
        pipelineDescriptor.colorAttachments[0].destinationRGBBlendFactor = MTLBlendFactorOneMinusSourceAlpha;

        pipelineDescriptor.colorAttachments[0].sourceAlphaBlendFactor = MTLBlendFactorSourceAlpha;
        pipelineDescriptor.colorAttachments[0].destinationAlphaBlendFactor = MTLBlendFactorOneMinusSourceAlpha;
    }
    
    NSError *error;
    _pipelineState = [_device newRenderPipelineStateWithDescriptor:pipelineDescriptor
                                                             error:&error];
    if(!_pipelineState)
    {
        NSLog(@"ERROR: Failed aquiring pipeline state: %@", error);
        return;
    }
}

- (void)buildLight
{
    material.ambient = 0.5;//simd_make_float3(10, 10, 10);
    material.diffuse = 1;//simd_make_float3(0.75, 0.75, 0.75);
    material.specular = 1;////assume that the amount of light reflection is equal to the intensity of the incoming light
    material.shininess = 5;

    lightData.position = simd_make_float4(1, 1, 1, 0);
    lightData.color = simd_make_float3(1, 1, 1);
        
    lightData.ambientIntensity = 1;//0.2;
    lightData.diffuseIntensity = 1;
    lightData.specularIntensity = 10;//0.75;

}

- (void)drawData:(CAMetalLayer *) layer
{
    // Create a new command buffer for each render pass to the current drawable.
    id <MTLCommandBuffer> commandBuffer = [_commandQueue commandBuffer];

    id<CAMetalDrawable> currentDrawable = [layer nextDrawable];

    // If the current drawable is nil, skip rendering this frame
    if(!currentDrawable)
    {
        return;
    }
    _drawableRenderDescriptor.colorAttachments[0].texture = currentDrawable.texture;
    
    id <MTLRenderCommandEncoder> renderEncoder =
        [commandBuffer renderCommandEncoderWithDescriptor:_drawableRenderDescriptor];

    [renderEncoder setVertexBuffer:_vertex offset:0 atIndex:VertexBufferIndexData];
    [renderEncoder setVertexBuffer:_cameraData offset:0 atIndex:VertexBufferIndexCamera];
    {
        uint64_t count =  clock_gettime_nsec_np(_CLOCK_MONOTONIC_RAW) / 100000000;
        Uniforms uniform;
        uniform.scale = 1;//0.25 + (1 + sin(count * 0.1));
        uniform.translation = 0;//sin(count * 0.1);
        Uniforms * p = _uniforms.contents;
        *p = uniform;
        [renderEncoder setVertexBuffer:_uniforms offset:0 atIndex:VertexBufferIndexScale];
        NSLog(@"scale %f",lightData.position.z);

        lightData.position.x = 725 * cos(count * 0.1);
        lightData.position.y = 725 * sin(count * 0.1);
        lightData.position.z = 725;
    }
    [renderEncoder setFragmentTexture:_texture atIndex:FragmentTextureIndexTexture];
    [renderEncoder setFragmentSamplerState:_samplerState atIndex:FragmentSamplerIndexSampler];
    int a = sizeof(Material);
    [renderEncoder setFragmentBytes:&material length:sizeof(Material) atIndex:FragmentBufferIndexMaterial];
    [renderEncoder setFragmentBytes:&lightData length:sizeof(LightData) atIndex:FragmentBufferIndexLightData];
    
    [renderEncoder setRenderPipelineState:_pipelineState];
    [renderEncoder setDepthStencilState:_depthStencilState];
//    [renderEncoder setFrontFacingWinding:MTLWindingCounterClockwise];
//    [renderEncoder setCullMode:MTLCullModeBack];
    [renderEncoder drawIndexedPrimitives:MTLPrimitiveTypeTriangle indexCount:6 indexType:MTLIndexTypeUInt16 indexBuffer:_index indexBufferOffset:5 * 6 * sizeof(uint16_t)];
    
    [renderEncoder drawIndexedPrimitives:MTLPrimitiveTypeTriangle indexCount:6 indexType:MTLIndexTypeUInt16 indexBuffer:_index indexBufferOffset:0];
    
    [renderEncoder drawIndexedPrimitives:MTLPrimitiveTypeTriangle indexCount:6 indexType:MTLIndexTypeUInt16 indexBuffer:_index indexBufferOffset:2 * 6 * sizeof(uint16_t)];
    
    [renderEncoder drawIndexedPrimitives:MTLPrimitiveTypeTriangle indexCount:6 indexType:MTLIndexTypeUInt16 indexBuffer:_index indexBufferOffset:1 * 6 * sizeof(uint16_t)];
    
    [renderEncoder drawIndexedPrimitives:MTLPrimitiveTypeTriangle indexCount:6 indexType:MTLIndexTypeUInt16 indexBuffer:_index indexBufferOffset:3 * 6 * sizeof(uint16_t)];
    
    [renderEncoder drawIndexedPrimitives:MTLPrimitiveTypeTriangle indexCount:6 indexType:MTLIndexTypeUInt16 indexBuffer:_index indexBufferOffset:4 * 6 * sizeof(uint16_t)];
    
    [renderEncoder endEncoding];
    [commandBuffer presentDrawable:currentDrawable];

    [commandBuffer commit];
    
    
}

@end


