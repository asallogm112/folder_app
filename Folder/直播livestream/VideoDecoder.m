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

-(instancetype)initWithBytes:(char *)bytes
{
    self = [super init];
    if (self) {
        [self setup:bytes];
    }
    return self;
}

-(void)setup:(char *)bytes{
    
    int index = 11;
    uint16_t sps_len = (bytes[index] << 8) | bytes[index + 1];
    uint8_t *sps = malloc(sps_len);
    memcpy(sps, bytes + index + 2, sps_len);
    
    index = index + 2 + 1 + sps_len; //0xe1
    uint16_t pps_len = (bytes[index] << 8) | bytes[index + 1];
    
    uint8_t *pps = malloc(pps_len);
    memcpy(pps, bytes + index + 2, pps_len);
    
    const uint8_t *sps_pps[2] = {sps,pps};
    
    size_t size[2] = {0};
    size[0] = sps_len;
    size[1] = pps_len;
    
    CMVideoFormatDescriptionCreateFromH264ParameterSets(NULL, 2, sps_pps, size, 4, &formatDesc);
    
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
