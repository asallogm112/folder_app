//
//  VideoExport.m
//  Folder
//
//  Created by chen on 2020/7/9.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "VideoExport.h"
#import <VideoToolbox/VideoToolbox.h>

#import "avcodec.h"
#import "avformat.h"
#import "avdevice.h"
#import "avutil.h"
#import "imgutils.h"


@interface VideoExport ()
{
    VTCompressionSessionRef _encoderSession;
    NSLock *_lock;
    BOOL _flag;
    FILE *_file;
}

@property (nonatomic, strong) AVURLAsset *asset;
@property (nonatomic, strong) NSMutableData *encodedData;
@property (nonatomic, strong) dispatch_group_t group;
@end

@implementation VideoExport

//大的了 orgnal: 13.56m : dy: 664 2939(6.33m) - mine:712 3686(6.79m) 210729:707 6874(6.74m)
//20210722: dy: mp4 6.6m, s: 1024x576, aac h264

-(instancetype)initWithURL:(NSURL *)URL{
    self = [super init];
    if (self) {
        self.asset = [AVURLAsset assetWithURL:URL];
        
        AVAssetTrack *videoTrack = [self.asset tracksWithMediaType:AVMediaTypeVideo].firstObject;

        VTCompressionSessionCreate(NULL, videoTrack.naturalSize.width, videoTrack.naturalSize.height, kCMVideoCodecType_H264, NULL, NULL, NULL, EncodeCallBack, (__bridge void *)self, &_encoderSession);

        _lock = [NSLock new];
        _encodedData = [NSMutableData data];
        
        NSString *path = [NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES) firstObject];
        
        path = [path stringByAppendingPathComponent:@"encode_mp4"];
        
        _file = fopen([path UTF8String], "wb");
        
        [self initEncoderSessionProperty];
    }
    return self;
}

-(void)initEncoderSessionProperty{
    
    //b frame
    VTSessionSetProperty(_encoderSession, kVTCompressionPropertyKey_AllowFrameReordering, kCFBooleanFalse);

    VTSessionSetProperty(_encoderSession, kVTCompressionPropertyKey_ProfileLevel, kVTProfileLevel_H264_High_AutoLevel);
    
    VTCompressionSessionPrepareToEncodeFrames(_encoderSession);
}

+ (instancetype)exportVideoWithURL:(NSURL *)videoURL completion:(void (^)(NSData *encodedData))completion{
    
    VideoExport *export = [[self alloc]initWithURL:videoURL];
    
    [export exportCompletion:completion];
    
    return export;
}
 
- (void)exportCompletion:(void (^)(NSData *encodedData))completion{
    
    
//    AVURLAsset *asset = self.asset;
//    AVAssetReader *reader = [AVAssetReader assetReaderWithAsset:asset error:nil];
//
//    AVAssetTrack *videoTrack = [asset tracksWithMediaType:AVMediaTypeVideo].firstObject;
//
//    AVAssetReaderTrackOutput *videoReaderOutput = [AVAssetReaderTrackOutput assetReaderTrackOutputWithTrack:videoTrack outputSettings:@{(id)kCVPixelBufferPixelFormatTypeKey:@(kCVPixelFormatType_420YpCbCr8Planar)}];
//
//
//
////    NSString *path = [NSBundle.mainBundle pathForResource:@"test" ofType:@"mp4"];
//
////    path = @"https://av.searchs.cn/tpvf/20210721/4838/1626859838/f8b0f401df9b40d1b39a25e76e03ed80/f8b0f401df9b40d1b39a25e76e03ed80.mp4";
////    path = @"https://folder-app.oss-cn-shanghai.aliyuncs.com/im/ff707f801f2199cc9a51db16f1096bb6/1620985116_1657325189.mp4";
//
//
//
//    if ([reader canAddOutput:videoReaderOutput]) {
//        [reader addOutput:videoReaderOutput];
//    }
//
//    [reader startReading];
//
//    dispatch_group_t group = dispatch_group_create();
//    _group = group;
//
//    dispatch_group_enter(group);
//
//    dispatch_async(dispatch_queue_create(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
//
//        while (reader.status == AVAssetReaderStatusReading) {
//
//            CMSampleBufferRef sampleBuffer = [videoReaderOutput copyNextSampleBuffer];
//
//            if (sampleBuffer) {
//
//                CVImageBufferRef imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer);
//
//                dispatch_group_enter(group);
//
//                VTCompressionSessionEncodeFrame(self->_encoderSession, imageBuffer, kCMTimeInvalid, kCMTimeInvalid, NULL, NULL, NULL);
//
//                CFRelease(imageBuffer);
//            }else{
//                dispatch_group_leave(group);
//            }
//        }
//    });
//
//    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
//
//        if (completion) {
//            completion(self.encodedData);
//        }
//
//        VTCompressionSessionCompleteFrames(self->_encoderSession, kCMTimeInvalid);
//        VTCompressionSessionInvalidate(self->_encoderSession);
//        CFRelease(self->_encoderSession);
//    });
}

#pragma mark - Callback
static void EncodeCallBack(void *outputCallbackRefCon,void *souceFrameRefCon,OSStatus status,VTEncodeInfoFlags infoFlags, CMSampleBufferRef sampleBuffer) {
    
    
    VideoExport *_self_ = (__bridge VideoExport *)outputCallbackRefCon;
        
    CFArrayRef attachments = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, NO);
    
    CFDictionaryRef attachment_dic = CFArrayGetValueAtIndex(attachments, 0);
    
    CFBooleanRef is_predictive = CFDictionaryGetValue(attachment_dic, kCMSampleAttachmentKey_DependsOnOthers);
    
    const char *start_code_bytes = "00000001";
    
    size_t start_code_length = (sizeof start_code_bytes) - 1;
    
    NSData *start_code_data = [NSData dataWithBytes:start_code_bytes length:start_code_length];
    
    NSMutableData *encodedData = _self_.encodedData;
    
    encodedData = [NSMutableData data];
    
    int NALU_header = 0;

    if (is_predictive == kCFBooleanFalse && _self_->_flag == NO) { //i frame
        _self_->_flag = YES;
        const uint8_t *sps_bytes, *pps_bytes;
        size_t sps_size, pps_size;
        
        CMFormatDescriptionRef formatDesc = CMSampleBufferGetFormatDescription(sampleBuffer);
        
        NSMutableData *mdata = [NSMutableData data];
        
        CMVideoFormatDescriptionGetH264ParameterSetAtIndex(formatDesc, 0, &sps_bytes, &sps_size, NULL, &NALU_header);
        CMVideoFormatDescriptionGetH264ParameterSetAtIndex(formatDesc, 1, &pps_bytes, &pps_size, NULL, &NALU_header);
        
        NSData *sps_data = [NSData dataWithBytes:sps_bytes length:sps_size]; //2764001f ac568050 05b9
        NSData *pps_data = [NSData dataWithBytes:pps_bytes length:pps_size]; //28ee3cb0

        [mdata appendData:start_code_data];
        [mdata appendData:sps_data];
        [mdata appendData:start_code_data];
        [mdata appendData:pps_data];
        
        
        fwrite(mdata.bytes,1, mdata.length, _self_->_file);
        
    }
    
    CMBlockBufferRef blockDataBuffer = CMSampleBufferGetDataBuffer(sampleBuffer);
    
    size_t totalLengthOut;
    char * compressed_data;
    CMBlockBufferGetDataPointer(blockDataBuffer, 0, NULL, &totalLengthOut, &compressed_data);
    
    size_t offset = 0;
    
    char *nalu_data = (char *)malloc(totalLengthOut);
    
    while (offset < totalLengthOut - start_code_length) {
        
        uint32_t nalu_length = 0;
        memcpy(&nalu_length, compressed_data + offset, start_code_length);
        
        nalu_length = CFSwapInt32BigToHost(nalu_length);
        
        memcpy(nalu_data, compressed_data + offset + start_code_length, nalu_length);
        
        offset += nalu_length + start_code_length;
        
        NSMutableData *mdata = [NSMutableData data];
        
//        [mdata appendBytes:start_code_bytes length:4];
        int len = ntohl(nalu_length);
        [mdata appendBytes:&len length:4];
        [mdata appendBytes:nalu_data length:nalu_length];
        
        fwrite(mdata.bytes,1, mdata.length, _self_->_file);
        
//        NSLog(@"----nalu_length : %d ---- : ",nalu_length);
    }
    
    dispatch_group_leave(_self_->_group);

}
@end
