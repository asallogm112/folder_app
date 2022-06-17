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
    
    int index = 11; //ipb 0x00 000000 0xff ...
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
    
    if (session != NULL) {
        VTDecompressionSessionInvalidate(session);
        session = NULL;
    }
    VTDecompressionOutputCallbackRecord callback;
    callback.decompressionOutputRefCon = (__bridge void *)self;
    callback.decompressionOutputCallback = decompressionOutputCallback;
    VTDecompressionSessionCreate(NULL, formatDesc, NULL, NULL, &callback, &session);
}

-(void)decode:(void *)data size:(size_t)size{

    CMSampleBufferRef sampleBuffer = NULL;
    CMBlockBufferRef dataBuffer = NULL;
    
    //+5: 0x17 00 000000
    CMBlockBufferCreateWithMemoryBlock(kCFAllocatorDefault, data + 5, size - 5, kCFAllocatorNull, NULL, 0, size - 5, 0, &dataBuffer);
    
    CMSampleBufferCreateReady(kCFAllocatorDefault, dataBuffer, formatDesc, 1, 0, NULL, 0, NULL, &sampleBuffer);

    CFArrayRef array = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, YES);
    CFMutableDictionaryRef dic = (CFMutableDictionaryRef)CFArrayGetValueAtIndex(array, 0);
    CFDictionarySetValue(dic, kCMSampleAttachmentKey_DisplayImmediately, kCFBooleanTrue);
    
    if (sampleBuffer && self.delegate) {
        [self.delegate didDecodeFrame:sampleBuffer];
    }else{
        VTDecompressionSessionDecodeFrame(session, sampleBuffer, kVTDecodeFrame_EnableAsynchronousDecompression, NULL, NULL);
    }
}

static void decompressionOutputCallback(void * CM_NULLABLE           decompressionOutputRefCon,
                                        void * CM_NULLABLE           sourceFrameRefCon,
                                        OSStatus status,
                                        VTDecodeInfoFlags            infoFlags,
                                        CM_NULLABLE CVImageBufferRef imageBuffer,
                                        CMTime presentationTimeStamp,
                                        CMTime presentationDuration )
{
    VideoDecoder *vc = (__bridge VideoDecoder *)decompressionOutputRefCon;
    if (imageBuffer && vc.delegate) {
        CMSampleBufferRef sampleBuffer = NULL;
        
        CMSampleBufferCreateForImageBuffer(NULL, imageBuffer, YES, NULL, NULL, vc->formatDesc, NULL, &sampleBuffer);
        [vc.delegate didDecodeFrame:sampleBuffer];
    }
}

-(void)dispose{
    if (session) {
        VTDecompressionSessionInvalidate(session);
        session = NULL;
    }
    CFRelease(formatDesc);
}

@end
