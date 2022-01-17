//
//  VideoExport.m
//  Folder
//
//  Created by chen on 2020/7/9.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "Mp4ExportVT.h"
#import <AVFoundation/AVFoundation.h>
#import <VideoToolbox/VideoToolbox.h>

#import "Mp4Muxer.hpp"
#import "mp4v2.h"
#import "Mp4ExportFF.h"

#import "TestMux.h"

struct Avcc { //todo
    uint8_t configurationVersion;
    uint8_t AVCProfileIndication;
    uint8_t profile_compatibility;
    uint8_t AVCLevelIndication;
    uint8_t reserved;
    uint8_t a;
    
};

@interface Mp4ExportVT ()
{
    VTCompressionSessionRef _vtSession;
    AudioConverterRef _auConvert;
    dispatch_group_t _group;
    size_t _frameIndex;
    Mp4Muxer _muxer;
    MP4FileHandle _mp4_handle;
    MP4TrackId _a_track_id;
    MP4TrackId _v_track_id;
    
    TestMux *_test;
}

@property (nonatomic, strong) AVURLAsset *asset;

@end

@implementation Mp4ExportVT

-(instancetype)initWithURL:(NSURL *)URL{
    self = [super init];
    if (self) {
        self.asset = [AVURLAsset assetWithURL:URL];
        
        [self initEncodeProperty];
    }
    return self;
}

-(void)initEncodeProperty{
    
    VTCompressionSessionCreate(NULL, 1920, 1080, kCMVideoCodecType_H264, NULL, NULL, NULL, VideoEncodeCallback, (__bridge void *)self, &_vtSession);
    
    VTSessionSetProperty(_vtSession, kVTCompressionPropertyKey_AllowFrameReordering, kCFBooleanFalse);//disallow b frame

    VTSessionSetProperty(_vtSession, kVTCompressionPropertyKey_ProfileLevel, kVTProfileLevel_H264_High_AutoLevel);
    VTSessionSetProperty(_vtSession, kVTCompressionPropertyKey_ExpectedFrameRate, (__bridge CFTypeRef)@(25));
    VTSessionSetProperty(_vtSession, kVTCompressionPropertyKey_MaxKeyFrameInterval, (__bridge CFTypeRef)@(50));
    VTSessionSetProperty(_vtSession, kVTCompressionPropertyKey_H264EntropyMode, kVTH264EntropyMode_CABAC);

    VTCompressionSessionPrepareToEncodeFrames(_vtSession);
    
    //au converter
    AudioStreamBasicDescription srcFmtDes;
    memset(&srcFmtDes, 0, sizeof(srcFmtDes));
    srcFmtDes.mSampleRate = 44100;
    srcFmtDes.mFormatID = kAudioFormatLinearPCM;
    srcFmtDes.mFormatFlags = kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked;
    srcFmtDes.mChannelsPerFrame = 1;
    srcFmtDes.mBitsPerChannel = 16;
    srcFmtDes.mFramesPerPacket = 1;
    srcFmtDes.mBytesPerFrame = srcFmtDes.mBitsPerChannel / 8 * srcFmtDes.mChannelsPerFrame;
    srcFmtDes.mBytesPerPacket = srcFmtDes.mBytesPerFrame ;
    
    AudioStreamBasicDescription dstFmtDes;
    memset(&dstFmtDes, 0, sizeof(dstFmtDes));
    dstFmtDes.mSampleRate = srcFmtDes.mSampleRate;
    dstFmtDes.mFormatID = kAudioFormatMPEG4AAC;
    dstFmtDes.mChannelsPerFrame = 1;
    dstFmtDes.mFramesPerPacket = 1024;
    
    AudioClassDescription encodeClass[2] =
    {{
        kAudioEncoderComponentType,kAudioFormatMPEG4AAC,kAppleSoftwareAudioCodecManufacturer
    },{
        kAudioEncoderComponentType,kAudioFormatMPEG4AAC,kAppleHardwareAudioCodecManufacturer
    }};
    
    AudioConverterNewSpecific(&srcFmtDes, &dstFmtDes, 2, encodeClass, &_auConvert);
    
    _test = [[TestMux alloc]init];
}

+ (instancetype)exportVideoWithURL:(NSURL *)videoURL completion:(void (^)(NSURL *mp4URL))completion{
    
    Mp4ExportVT *muxer = [[self alloc] initWithURL:videoURL];

    [muxer exportCompletion:completion];
//
//    Mp4ExportFF *aa = [[Mp4ExportFF alloc]init];
//
//    [aa remux:videoURL];
    
    return NULL;
}
 
- (void)exportCompletion:(void (^)(NSURL *mp4URL))completion{
    
    NSString *path = [NSBundle.mainBundle pathForResource:@"yan_hua.mp4" ofType:nil];
    NSData *dd = [[NSData dataWithContentsOfFile:path] subdataWithRange:NSMakeRange(0, 111)];
    
//    self->_muxer.demuxPath(path.UTF8String);
    
    path = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
    
    path = [path stringByAppendingPathComponent:@"aa.mp4"];

//    self->_muxer.createPath(path.UTF8String);
    
    AVAssetReader *reader = [AVAssetReader assetReaderWithAsset:self.asset error:nil];
    
    //video track
    AVAssetTrack *video_track = [self.asset tracksWithMediaType:AVMediaTypeVideo].firstObject;
    
    NSDictionary *videoSettings = @{(id)kCVPixelBufferPixelFormatTypeKey:@(kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange)};
    
    AVAssetReaderOutput *video_reader_out = [AVAssetReaderTrackOutput assetReaderTrackOutputWithTrack:video_track
                                                                outputSettings:videoSettings];
    //audio track
    AVAssetTrack *audio_track = [self.asset tracksWithMediaType:AVMediaTypeAudio].firstObject;

    AVAssetReaderTrackOutput *audio_reader_out = [AVAssetReaderTrackOutput assetReaderTrackOutputWithTrack:audio_track outputSettings:@{AVFormatIDKey:@(kAudioFormatLinearPCM)}];

    [reader addOutput:video_reader_out];
    [reader addOutput:audio_reader_out];
    [reader startReading];
    
    dispatch_group_t group = dispatch_group_create();
    _group = group;
    
    //video
    dispatch_group_enter(group);
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        
        while (reader.status == AVAssetReaderStatusReading) {
            
            CMSampleBufferRef sampleBuffer = [video_reader_out copyNextSampleBuffer];
            if (sampleBuffer == NULL) {
                dispatch_group_leave(group);
                VTCompressionSessionCompleteFrames(self->_vtSession, kCMTimeInvalid);
                VTCompressionSessionInvalidate(self->_vtSession);
                CFRelease(self->_vtSession);
                break;
            }
            
            self->_frameIndex ++;
            CVImageBufferRef imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer);
            CMTime pts = CMTimeMake(self->_frameIndex, 25);
            CMTime duration = CMTimeMake(1, 25);
            
//            dispatch_group_enter(group);
//            VTCompressionSessionEncodeFrame(self->_vtSession, imageBuffer, pts, duration, NULL, NULL, NULL);
            
            [self->_test encode:sampleBuffer];
            
            CFRelease(sampleBuffer);
        }
    });

    //audio
    dispatch_group_enter(group);
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        
        while (reader.status == AVAssetReaderStatusReading) {

            CMSampleBufferRef sampleBuffer = [audio_reader_out copyNextSampleBuffer];
            if (sampleBuffer == NULL) {
                dispatch_group_leave(group);
                break;
            }
            //----- encode audio-----
            AudioBufferList in_bufferList;
            CMBlockBufferRef dataBlock;
            CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(sampleBuffer, NULL, &in_bufferList, sizeof(in_bufferList), NULL, NULL, 0, &dataBlock);

            UInt32 outputDataPacketSize = 1;

            AudioBuffer in_buffer = in_bufferList.mBuffers[0];
            
            AudioBufferList out_bufferList;
            out_bufferList.mNumberBuffers = 1;
            out_bufferList.mBuffers[0] = in_buffer;

            AudioConverterFillComplexBuffer(self->_auConvert, AudioConverterCallback, &in_bufferList, &outputDataPacketSize, &out_bufferList, NULL);

            uint8_t *data = (uint8_t *)out_bufferList.mBuffers[0].mData;
            UInt32 dataSize = out_bufferList.mBuffers[0].mDataByteSize;

//            self->_muxer.addAudioFrame(data, dataSize);
            CFRelease(dataBlock);
            CFRelease(sampleBuffer);
        }
    });
    
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        
//        self->_muxer.finish();
//        NSData *data = [NSData dataWithContentsOfFile:path];
//        data = [data subdataWithRange:NSMakeRange(0, 222)];
//
//        self->_muxer.demuxPath(path.UTF8String);
        
        [self->_test finish];
        
        if (completion) {
            completion([NSURL fileURLWithPath:path]);
        }
    });
}

#pragma mark -- Callback --
static void VideoEncodeCallback(void *callbackRefCon,void *srcFrameRefCon,OSStatus status,VTEncodeInfoFlags infoFlags, CMSampleBufferRef sampleBuffer) {
    
    Mp4ExportVT *_self = (__bridge Mp4ExportVT *)callbackRefCon;
    
    CFArrayRef attachmentsArray = CMSampleBufferGetSampleAttachmentsArray(sampleBuffer, NO);

    CFDictionaryRef attachment_dic = (CFDictionaryRef)CFArrayGetValueAtIndex(attachmentsArray, 0);

    CFBooleanRef NotSync = (CFBooleanRef)CFDictionaryGetValue(attachment_dic, kCMSampleAttachmentKey_DependsOnOthers);
    
    BOOL keyFrame = NO;
    if (NotSync == kCFBooleanFalse) { //i frame
        keyFrame = YES;
    }
    
    CMVideoFormatDescriptionRef format = CMSampleBufferGetFormatDescription(sampleBuffer);
    CFDictionaryRef avcC_dic = (CFDictionaryRef)CMFormatDescriptionGetExtension(format, (__bridge CFStringRef)@"SampleDescriptionExtensionAtoms"); //avcC FormatName

    CFStringRef avcC_key = (__bridge CFStringRef)@"avcC";
    CFDataRef data = (CFDataRef)CFDictionaryGetValue(avcC_dic, avcC_key);
    
    UInt8 buffer;
    uint32_t length = (uint32_t)CFDataGetLength(data);
    CFDataGetBytes(data, CFRangeMake(0, length), &buffer);

    // avcc: 01640028 ffe1000c 27640028 ac568078 0227e540 01000428 ee3cb0fd f8f800: 31
    NSData *avcc = [NSData dataWithBytes:&buffer length:length];
    _self->_muxer.addAvcC((uint8_t *)avcc.bytes, avcc.length);
    
    CMBlockBufferRef dataBlockBuffer = CMSampleBufferGetDataBuffer(sampleBuffer);

    size_t totalLengthOut;
    
    char *compressed_data;
    CMBlockBufferGetDataPointer(dataBlockBuffer, 0, NULL, &totalLengthOut, &compressed_data);

    NSLog(@"---- _frameIndex : %zu ---- : ",_self->_frameIndex);
    if (_self->_frameIndex >= 200) {
        
        NSLog(@"---- : %@ ---- : ",@"_frameIndex = 200");
    }
    
    size_t offset = 0;
    
    if (keyFrame) {
        _self->_muxer.addVideoKeyFrame((uint8_t *)compressed_data, (uint32_t)totalLengthOut,_self->_frameIndex);
    }else{
        _self->_muxer.addVideoFrame((uint8_t *)compressed_data, (uint32_t)totalLengthOut);
    }

    while (offset < totalLengthOut - 4 && offset < 0) {

        uint32_t nalu_length = 0;
        memcpy(&nalu_length, compressed_data + offset, 4);

        nalu_length = CFSwapInt32BigToHost(nalu_length);
        
        uint8_t *nalu_bytes = (uint8_t *)malloc(nalu_length);
        memcpy(nalu_bytes, compressed_data + offset + 4, nalu_length);
        
        offset += nalu_length + 4;
        
        NSLog(@"---- nalu_length : %u ---- : ",nalu_length);
        
//        if (_self->_mp4_handle) {
//            MP4WriteSample(_self->_mp4_handle, _self->_v_track_id, nalu_bytes, nalu_length, MP4_INVALID_DURATION);
//        }
        
        uint8_t *aa = (uint8_t *)malloc(nalu_length + 4);
        
        aa[0] = nalu_length>>24;
        aa[1] = nalu_length>>16;
        aa[2] = nalu_length>>8;
        aa[3] = nalu_length>>0;
        
        memcpy(aa + 4, nalu_bytes, nalu_length);
        
        free(nalu_bytes);
    }
//    dispatch_group_leave(_self->_group);
}

//audio converter
OSStatus AudioConverterCallback(AudioConverterRef               inAudioConverter,
                                UInt32 *                        ioNumberDataPackets,
                                AudioBufferList *               ioData,
                                AudioStreamPacketDescription  **outDataPacketDescription,
                                void * __nullable               inUserData){
    
    AudioBufferList *in_bufferList = (AudioBufferList *)inUserData;
    ioData->mBuffers[0].mData = in_bufferList->mBuffers[0].mData;
    ioData->mBuffers[0].mDataByteSize = in_bufferList->mBuffers[0].mDataByteSize;
    ioData->mBuffers[0].mNumberChannels = in_bufferList->mBuffers[0].mNumberChannels;
    
    return 0;
}

@end
