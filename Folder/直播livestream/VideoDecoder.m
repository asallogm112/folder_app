//
//  VideoDecoder.m
//  Folder
//
//  Created by chen on 2022/5/30.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "VideoDecoder.h"
#import <VideoToolbox/VideoToolbox.h>

@interface VideoDecoder ()
{
    VTDecompressionSessionRef session;
    CMVideoFormatDescriptionRef formatDesc;
}

@end

@implementation VideoDecoder

-(instancetype)initWithData:(const uint8_t * __nonnull const * __nonnull)data size:(size_t *)size
{
    self = [super init];
    if (self) {
        [self setup:data size:size];
    }
    return self;
}

-(void)setup:(const uint8_t * __nonnull const * __nonnull)data size:(size_t *)size{
    
    CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, data, size, 4, &formatDesc);
    
    VTDecompressionOutputCallbackRecord callback;
    callback.decompressionOutputRefCon = (__bridge void *)self;
    callback.decompressionOutputCallback = decompressionOutputCallback;
    VTDecompressionSessionCreate(NULL, formatDesc, NULL, NULL, &callback, &session);
    
}

-(void)decode:(void *)data size:(size_t)size{
    CMSampleBufferRef sample = NULL;
    CMBlockBufferRef block = NULL;
    
    CMBlockBufferCreateWithMemoryBlock(NULL, data, size, NULL, NULL, 0, size, 0, &block);
    
    size_t sampleSizeArray[1] = {size};
    CMSampleBufferCreateReady(NULL, block, formatDesc, 1, 0, NULL, 1, sampleSizeArray, &sample);
    
    if (self.delegate) {
        [self.delegate didDecodeFrame:sample];
    }
    
    VTDecompressionSessionDecodeFrame(session, sample, kVTDecodeFrame_EnableAsynchronousDecompression, sample, NULL);
    
//    CFRelease(block);
//    CFRelease(sample);
}

static void decompressionOutputCallback(void * CM_NULLABLE decompressionOutputRefCon,
                                        void * CM_NULLABLE sourceFrameRefCon,
                                        OSStatus status,
                                        VTDecodeInfoFlags            infoFlags,
                                        CM_NULLABLE CVImageBufferRef imageBuffer,
                                        CMTime presentationTimeStamp,
                                        CMTime presentationDuration )
{
    if (imageBuffer == NULL) {
        NSLog(@"--- --  : %@ --- : ",@"imageBuffer == null");
    }else{
        NSLog(@"--- --  : %@ --- : ",@"222");
    }
}

- (void)dealloc
{
    VTDecompressionSessionInvalidate(session);
    session = NULL;
}
@end
