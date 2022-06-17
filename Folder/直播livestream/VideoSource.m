//
//  VideoSource.m
//  Folder
//
//  Created by chen on 2022/5/17.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "VideoSource.h"
#import <UIKit/UIKit.h>
#import <AVKit/AVKit.h>
#import <VideoToolbox/VideoToolbox.h>
#import "AVFrame.h"


@interface VideoSource ()<AVCaptureVideoDataOutputSampleBufferDelegate,AVCaptureAudioDataOutputSampleBufferDelegate>
{
    VTCompressionSessionRef _compressionSession;
    NSData *_sps;
    NSData *_pps;
    uint64_t frameCount;
}

@property (nonatomic, strong) AVCaptureSession *captureSession;
@property (nonatomic, assign) BOOL running;
@end

@implementation VideoSource

- (instancetype)initWithView:(UIView *)view
{
    self = [super init];
    if (self) {
        [self setup:view];
    }
    return self;
}

-(void)setup:(UIView *)view{
    
    AVCaptureSession *session = [[AVCaptureSession alloc]init];
    self.captureSession = session;
    session.sessionPreset = AVCaptureSessionPreset1280x720;
    
    AVCaptureDevice *device = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo];
    
    AVCaptureDeviceInput *input = [AVCaptureDeviceInput deviceInputWithDevice:device error:nil];
    
    [session addInput:input];
    
    AVCaptureVideoDataOutput *output = [[AVCaptureVideoDataOutput alloc]init];
    output.alwaysDiscardsLateVideoFrames = YES;
    output.videoSettings = @{(id)kCVPixelBufferPixelFormatTypeKey:
                            @(kCVPixelFormatType_420YpCbCr8BiPlanarFullRange)};
    [output setSampleBufferDelegate:self queue:dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)];
    [session addOutput:output];
    
    AVCaptureConnection *conn = [output connectionWithMediaType:AVMediaTypeVideo];
    conn.videoOrientation = AVCaptureVideoOrientationPortrait;
    
    AVCaptureVideoPreviewLayer *layer = [AVCaptureVideoPreviewLayer layerWithSession:session];
    layer.frame = UIScreen.mainScreen.bounds;
    [view.layer insertSublayer:layer atIndex:0];
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        
        [self.captureSession startRunning];
        [self init_compressionSession];
    });
}

-(void)startRunning{
    self.running = !self.running;
}

-(void)captureOutput:(AVCaptureOutput *)output didOutputSampleBuffer:(CMSampleBufferRef)sampleBuffer fromConnection:(AVCaptureConnection *)connection{
    
    if (self.running == true) {
        CVImageBufferRef imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer);
        
        frameCount ++;
        uint32_t timestamp = CACurrentMediaTime() * 1000;
        
        VTCompressionSessionEncodeFrame(_compressionSession, imageBuffer, CMTimeMake(frameCount, 25), CMTimeMake(frameCount, 25), NULL, (__bridge void *)@(timestamp), NULL);
    }
}

-(void)init_compressionSession{
    
    if (_compressionSession != NULL) {
        VTCompressionSessionCompleteFrames(_compressionSession, kCMTimeZero);
        VTCompressionSessionInvalidate(_compressionSession);
        _compressionSession = NULL;
    }
    if (_compressionSession == NULL) {
        VTCompressionSessionCreate(NULL, 720, 1280, kCMVideoCodecType_H264, NULL, NULL, NULL, CompressionOutputCallback, (__bridge void *)self, &_compressionSession);
        VTSessionSetProperty(_compressionSession, kVTCompressionPropertyKey_ExpectedFrameRate, (CFTypeRef)@(25));
        VTCompressionSessionPrepareToEncodeFrames(_compressionSession);
    }
}

static void CompressionOutputCallback(void * CM_NULLABLE outputCallbackRefCon,
                                void * CM_NULLABLE sourceFrameRefCon,
                                OSStatus status,
                                VTEncodeInfoFlags infoFlags,
                                CM_NULLABLE CMSampleBufferRef sampleBuffer)
{
    VideoSource *vc = (__bridge VideoSource*)outputCallbackRefCon;
    
    NSNumber *timestamp = (__bridge NSNumber *)sourceFrameRefCon;
    
    CFArrayRef array = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, YES);
    CFDictionaryRef dic = CFArrayGetValueAtIndex(array, 0);
    CFBooleanRef is_keyframe = CFDictionaryGetValue(dic, kCMSampleAttachmentKey_DependsOnOthers);
    bool keyframe = CFBooleanGetValue(is_keyframe) == false;
    
    if (vc->_sps == nil || vc->_pps == nil) {
        CMFormatDescriptionRef formatDesc = CMSampleBufferGetFormatDescription(sampleBuffer);
        const uint8_t *sps; size_t sps_size;
        const uint8_t *pps; size_t pps_size;
        CMVideoFormatDescriptionGetH264ParameterSetAtIndex(formatDesc, 0, &sps, &sps_size, NULL, NULL);
        CMVideoFormatDescriptionGetH264ParameterSetAtIndex(formatDesc, 1, &pps, &pps_size, NULL, NULL);
        vc->_sps = [NSData dataWithBytes:sps length:sps_size];
        vc->_pps = [NSData dataWithBytes:pps length:pps_size];
    }
    
    size_t totalLength;
    char  *dataPointer;
    CMBlockBufferRef dataBuffer = CMSampleBufferGetDataBuffer(sampleBuffer);
    CMBlockBufferGetDataPointer(dataBuffer, 0, NULL, &totalLength, &dataPointer);
    
    int offset = 0;
    while (offset < totalLength) {
        
        uint32_t nalu = 0;
        memcpy(&nalu, dataPointer + offset, 4);
        
        nalu = CFSwapInt32BigToHost(nalu);
        
        offset += 4;
        
        NSData *data = [NSData dataWithBytes:dataPointer + offset length:nalu];
        offset += nalu;
        
        AVFrame *frame = [[AVFrame alloc]init];
        frame.data = data;
        frame.keyframe = keyframe;
        frame.timestamp = [timestamp unsignedIntValue];
        frame.sps = vc->_sps;
        frame.pps = vc->_pps;
        
        if (vc.delegate && [vc.delegate respondsToSelector:@selector(didEncodeVideo:)]) {
            [vc.delegate didEncodeVideo:frame];
        }
    }
}

- (void)dealloc
{
    if (_compressionSession != NULL) {
        VTCompressionSessionCompleteFrames(_compressionSession, kCMTimeZero);
        VTCompressionSessionInvalidate(_compressionSession);
        CFRelease(_compressionSession);
        _compressionSession = NULL;
    }
}
@end
