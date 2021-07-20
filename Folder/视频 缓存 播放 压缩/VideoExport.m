//
//  VideoExport.m
//  Folder
//
//  Created by chen on 2020/7/9.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "VideoExport.h"
#import <VideoToolbox/VideoToolbox.h>
#import <CoreImage/CoreImage.h>

@interface VideoExport ()

@property (nonatomic, strong) AVURLAsset *asset;
@property (nonatomic, strong) NSURL *outputURL;
  
@end

@implementation VideoExport

-(instancetype)initWithURL:(NSURL *)URL{ //大的了 : dy: 664 2939 - 712 3686(mine) 0729 ->707 6874
    self = [super init];
    if (self) {
        self.asset = [AVURLAsset assetWithURL:URL];
        NSString *dir = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
        
        int timestamp = [[NSDate date] timeIntervalSince1970];
        NSString *filePath = [dir stringByAppendingPathComponent:[NSString stringWithFormat:@"%d.mp4",timestamp]];
        BOOL exists = [[NSFileManager defaultManager] fileExistsAtPath:filePath];
        if (exists == YES) {
            [[NSFileManager defaultManager] removeItemAtPath:filePath error:nil];
        }
        self.outputURL = [NSURL fileURLWithPath:filePath];
    }
    return self;
}

+ (void)exportVideoWithURL:(NSURL *)videoURL completion:(void (^)(NSURL *outputURL))completion{
    
    VideoExport *export = [[self alloc]initWithURL:videoURL];
    
    [export exportCompletion:completion];
}
 
- (void)exportCompletion:(void (^)(NSURL *outputURL))completion{
    
    AVAsset *asset = self.asset;
    AVAssetReader *reader = [AVAssetReader assetReaderWithAsset:asset error:nil];
    
    AVAssetReaderTrackOutput *videoOutput = [AVAssetReaderTrackOutput assetReaderTrackOutputWithTrack:[asset tracksWithMediaType:AVMediaTypeVideo].firstObject outputSettings:@{(id)kCVPixelBufferPixelFormatTypeKey:@(kCVPixelFormatType_32RGBA)}];
      
    AVAssetReaderTrackOutput *audioOutput = [AVAssetReaderTrackOutput assetReaderTrackOutputWithTrack:[asset tracksWithMediaType:AVMediaTypeAudio].firstObject outputSettings:@{AVFormatIDKey:@(kAudioFormatLinearPCM)}];
    
    if ([reader canAddOutput:videoOutput]) {
        [reader addOutput:videoOutput];
    }
    if ([reader canAddOutput:audioOutput]) {
        [reader addOutput:audioOutput];
    }
    
    AVAssetWriter *writer = [AVAssetWriter assetWriterWithURL:self.outputURL fileType:AVFileTypeMPEG4 error:nil];
    
    AVAssetWriterInput *videoInput = [AVAssetWriterInput assetWriterInputWithMediaType:AVMediaTypeVideo outputSettings:[self video_settings]];
    
    AVAssetWriterInput *audioInput = [AVAssetWriterInput assetWriterInputWithMediaType:AVMediaTypeAudio outputSettings:[self audio_settings]];

    if ([writer canAddInput:videoInput]) {
        [writer addInput:videoInput];
    }
    if ([writer canAddInput:audioInput]) {
        [writer addInput:audioInput];
    }
    
    [reader startReading];
    [writer startWriting];
    [writer startSessionAtSourceTime:kCMTimeZero];
    
    dispatch_queue_t videoQueue = dispatch_queue_create("Video Queue", DISPATCH_QUEUE_SERIAL);
    dispatch_queue_t audioQueue = dispatch_queue_create("Audio Queue", DISPATCH_QUEUE_SERIAL);
    dispatch_group_t group = dispatch_group_create();
    
    dispatch_group_enter(group);
    
    [videoInput requestMediaDataWhenReadyOnQueue:videoQueue usingBlock:^{
        
        while ([videoInput isReadyForMoreMediaData]) {
            if ([reader.outputs containsObject:videoOutput] == NO) {
                [reader addOutput:videoOutput];
            }
            CMSampleBufferRef sampleBuffer = [videoOutput copyNextSampleBuffer];
            if (sampleBuffer) {
                [videoInput appendSampleBuffer:sampleBuffer];
                CFRelease(sampleBuffer);
            } else {
                //Before calling this method, you must ensure that the receiver is attached to an AVAssetWriter via a prior call to -addInput: and that -startWriting has been called on the asset writer.
                [videoInput markAsFinished];
                dispatch_group_leave(group);
                break;
            }
        }
    }];
    
    dispatch_group_enter(group);
    
    [audioInput requestMediaDataWhenReadyOnQueue:audioQueue usingBlock:^{
        
        while ([audioInput isReadyForMoreMediaData]) {
            if ([reader.outputs containsObject:audioOutput] == NO) {
                [reader addOutput:audioOutput];
            }
            CMSampleBufferRef sampleBuffer = [audioOutput copyNextSampleBuffer];
            if (sampleBuffer) {
                [audioInput appendSampleBuffer:sampleBuffer];
                CFRelease(sampleBuffer);
            } else {
                [audioInput markAsFinished];
                dispatch_group_leave(group);
                break;
            }
        }
    }];
    
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        [writer finishWritingWithCompletionHandler:^{
            completion(self.outputURL);
        }];
    });
}
  
   
-(void)FHD_Format{ //full definition ->3000/kbps
    
}

-(void)HD_Format{ //high definition ->1500/kbps
    
}
 
-(NSDictionary *)video_settings{
    VTIsHardwareDecodeSupported(kCMVideoCodecType_HEVC);
    
    NSMutableDictionary *settings = [NSMutableDictionary new];
       
    NSMutableDictionary *compress = [NSMutableDictionary new];
    //150 kbps
    [compress setValue:@(3000) forKey:AVVideoAverageBitRateKey]; //bits per second, H.264 only
    [compress setValue:@(25) forKey:AVVideoExpectedSourceFrameRateKey]; //frames per second
    
    //douyin: HEVC_Main_AutoLevel my:2021/07/13: kVTProfileLevel_HEVC_Main_AutoLevel
    [compress setValue:(id)AVVideoProfileLevelH264HighAutoLevel forKey:AVVideoProfileLevelKey];
    
    [settings setValue:AVVideoCodecTypeH264 forKey:AVVideoCodecKey];
    [settings setValue:compress forKey:AVVideoCompressionPropertiesKey];
    
    AVAssetTrack *videoTrack = [self.asset tracksWithMediaType:AVMediaTypeVideo].firstObject;
    CGSize size = videoTrack.naturalSize;
    
    [settings setValue:@(size.width) forKey:AVVideoWidthKey];
    [settings setValue:@(size.height) forKey:AVVideoHeightKey];
    
    return settings;
}

-(NSDictionary *)audio_settings{
     
    AudioChannelLayout stereoChannelLayout = {
        .mChannelLayoutTag = kAudioChannelLayoutTag_Stereo,
        .mChannelBitmap = kAudioChannelBit_Left,
        .mNumberChannelDescriptions = 0,
    };
    NSData *channelLayoutAsData = [NSData dataWithBytes:&stereoChannelLayout length:offsetof(AudioChannelLayout, mChannelDescriptions)];
    NSDictionary *audioSettings = @{
                                    AVFormatIDKey : @(kAudioFormatMPEGLayer3),
                                    AVEncoderBitRateKey : @(160 * 1024),
                                    AVSampleRateKey : @(44100),
                                    AVNumberOfChannelsKey : @(2),
                                    AVChannelLayoutKey : channelLayoutAsData};
    return audioSettings;
}

@end
