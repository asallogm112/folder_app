//
//  AudioSource.m
//  Folder
//
//  Created by chen on 2022/5/18.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "AudioSource.h"
#import <AudioToolbox/AudioToolbox.h>
#import <AudioToolbox/AudioFormat.h>
#import <AVKit/AVKit.h>

@interface AudioSource ()
{
    AudioComponentInstance _compInstance;
    AudioConverterRef _converter;
    char *aac_buf;
    AudioStreamBasicDescription stream_fmt;
}

@property (nonatomic, strong) NSMutableData *audio_data;
@property (nonatomic, assign) bool running;
@property (nonatomic, assign) int channels;
@end

@implementation AudioSource

- (instancetype)init
{
    self = [super init];
    if (self) {
        [self setup];
    }
    return self;
}

-(void)setup{
     
    aac_buf = malloc(500);
    self.channels = 1;
    self.audio_data = [NSMutableData data];
    
    AudioComponentDescription desc = {0};
    desc.componentType = kAudioUnitType_Output;
    desc.componentSubType = kAudioUnitSubType_RemoteIO;
    desc.componentManufacturer = kAudioUnitManufacturer_Apple;
    
    AudioComponent component = AudioComponentFindNext(NULL, &desc);
    AudioComponentInstanceNew(component, &_compInstance);
    
    //asbd
    stream_fmt.mSampleRate = 44100;
    stream_fmt.mFormatID = kAudioFormatLinearPCM;
    stream_fmt.mFormatFlags = kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked;;
    stream_fmt.mChannelsPerFrame = self.channels;
    stream_fmt.mBitsPerChannel = 16;
    stream_fmt.mFramesPerPacket = 1;
    stream_fmt.mBytesPerFrame = 2 * stream_fmt.mChannelsPerFrame;
    stream_fmt.mBytesPerPacket = stream_fmt.mBytesPerFrame * 1;
    
    AudioUnitSetProperty(_compInstance, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Output, 1, &stream_fmt, sizeof(stream_fmt));
    uint32_t enable = 1;
    AudioUnitSetProperty(_compInstance, kAudioOutputUnitProperty_EnableIO, kAudioUnitScope_Input, 1, &enable, sizeof(enable));
    
    AURenderCallbackStruct callback = {0};
    callback.inputProc = AudioRenderCallback;
    callback.inputProcRefCon = (__bridge void *)self;
    
    AudioUnitSetProperty(_compInstance, kAudioOutputUnitProperty_SetInputCallback, kAudioUnitScope_Global, 1, &callback, sizeof(callback));
    
    AudioUnitInitialize(_compInstance);
    
    AVAudioSession *session = [AVAudioSession sharedInstance];
    [session setPreferredSampleRate:44100 error:nil];
    
    [session setCategory:AVAudioSessionCategoryPlayAndRecord withOptions:AVAudioSessionCategoryOptionDefaultToSpeaker error:nil];
    [session setActive:YES error:nil];
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        AudioOutputUnitStart(self->_compInstance);
    });
}

//--- create audio converter ---
-(void)create_converter{

    stream_fmt.mFormatID = kAudioFormatLinearPCM;
    stream_fmt.mFormatFlags = kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked;
    stream_fmt.mSampleRate = 44100;
    stream_fmt.mChannelsPerFrame = self.channels;
    stream_fmt.mBitsPerChannel = 16;
    stream_fmt.mFramesPerPacket = 1;
    stream_fmt.mBytesPerFrame = 2 * stream_fmt.mChannelsPerFrame;
    stream_fmt.mBytesPerPacket = stream_fmt.mBytesPerFrame;
    
    AudioStreamBasicDescription convert_fmt = {0};
    convert_fmt.mSampleRate = 44100;
    convert_fmt.mFormatID = kAudioFormatMPEG4AAC;
    convert_fmt.mChannelsPerFrame = 1;
    convert_fmt.mFramesPerPacket = 1024;

    AudioClassDescription classDesc[2] = {
        {
            kAudioEncoderComponentType,
            kAudioFormatMPEG4AAC,
            kAppleHardwareAudioCodecManufacturer
        },
        {
            kAudioEncoderComponentType,
            kAudioFormatMPEG4AAC,
            kAppleSoftwareAudioCodecManufacturer
        }
    };

    AudioConverterNewSpecific(&stream_fmt, &convert_fmt, 2, classDesc, &_converter);
}

-(void)toggleRunning{
    self.running = !self.running;
    if (self.running) {
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
//            AudioOutputUnitStart(self->_compInstance);
        });
    }else{
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
//            AudioOutputUnitStop(self->_compInstance);
        });
    }
}

OSStatus AudioRenderCallback(void *                             inRefCon,
                             AudioUnitRenderActionFlags *       ioActionFlags,
                             const AudioTimeStamp *             inTimeStamp,
                             UInt32                             inBusNumber,
                             UInt32                             inNumberFrames,
                             AudioBufferList * __nullable       ioData)
{
    
    AudioSource *vc = (__bridge AudioSource *)inRefCon;

    AudioBufferList rendered_buffer = {0};
    rendered_buffer.mNumberBuffers = 1;

    AudioUnitRender(vc->_compInstance, ioActionFlags, inTimeStamp, inBusNumber, inNumberFrames, &rendered_buffer);
    
    NSData *data = [NSData dataWithBytes:rendered_buffer.mBuffers[0].mData length:rendered_buffer.mBuffers[0].mDataByteSize];
    
    [vc->_audio_data appendData:data];
    
    if (vc->_audio_data.length >= vc->_channels * 2 * 1024) {
        [vc convert_audio];
    }

    return 0;
}

-(void)convert_audio{

    if (_converter == NULL) {
        [self create_converter];
    }
    
    UInt32 dataByteSize = self.channels * 2 * 1024;
    
    char *buf = malloc(dataByteSize);
    memcpy(buf, _audio_data.bytes, dataByteSize);

    AudioBufferList convert_inBuffer = {0};
    convert_inBuffer.mNumberBuffers = 1;
    convert_inBuffer.mBuffers[0].mData = buf;
    convert_inBuffer.mBuffers[0].mDataByteSize = dataByteSize;

    AudioBufferList convert_outBuffer = {0};
    convert_outBuffer.mNumberBuffers = 1;
    convert_outBuffer.mBuffers[0].mData = aac_buf;
    convert_outBuffer.mBuffers[0].mDataByteSize = 502;

    //--- convert audio ---
    UInt32 converted_size;
    AudioConverterFillComplexBuffer(self->_converter, AudioConvertCallback, &convert_inBuffer, &converted_size, &convert_outBuffer, NULL);
    
    free(buf);
    [_audio_data replaceBytesInRange:NSMakeRange(0, dataByteSize) withBytes:NULL length:0];
    
    if (self.running && self.delegate && [self.delegate respondsToSelector:@selector(didEncodeAudio:)]) {
        
        AVFrame *frame = [[AVFrame alloc]init];
        
        frame.data = [NSData dataWithBytes:convert_outBuffer.mBuffers[0].mData length:convert_outBuffer.mBuffers[0].mDataByteSize];
        
        [self.delegate didEncodeAudio:frame];
    }
}


OSStatus AudioConvertCallback(AudioConverterRef               inAudioConverter,
                              UInt32 *                        ioNumberDataPackets,
                              AudioBufferList *               ioData,
                              AudioStreamPacketDescription * __nullable * __nullable outDataPacketDescription,
                              void * __nullable               inUserData)
{
    AudioBufferList *inputAudioData = inUserData;
    
    ioData->mNumberBuffers = inputAudioData->mNumberBuffers;
    ioData->mBuffers[0].mData = inputAudioData->mBuffers[0].mData;
    ioData->mBuffers[0].mDataByteSize = inputAudioData->mBuffers[0].mDataByteSize;
    
    return 0;
}

- (void)dealloc
{
    AudioOutputUnitStop(_compInstance);
    AudioConverterDispose(_converter);
    AudioComponentInstanceDispose(_compInstance);
    _converter = NULL;
    _compInstance = NULL;
    free(aac_buf);
}
@end
