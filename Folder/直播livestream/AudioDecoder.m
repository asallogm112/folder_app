//
//  AudioDecoder.m
//  Folder
//
//  Created by chen on 2022/5/30.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "AudioDecoder.h"
#import <pthread.h>
#import <AudioToolbox/AudioToolbox.h>

@interface AudioDecoder ()
{
    AudioQueueRef queue;
    pthread_mutex_t lock;
    pthread_cond_t cond;
    AudioQueueBufferRef bufArray[5];
    uint8_t adts[7];
}

@end

@implementation AudioDecoder

-(instancetype)initWithBytes:(char *)bytes
{
    self = [super init];
    if (self) {
        [self setup:bytes];
    }
    return self;
}

-(void)setup:(char *)bytes{
    
    pthread_mutex_init(&lock, 0);
    pthread_cond_init(&cond, 0);
    
    uint8_t profile = 2 - 1; //LC
    uint8_t channels = bytes[3] >> 3;    //channels
    channels = 2;
    uint8_t sample_idx = 4; //44100
    
    adts[0] = 0xff;
    adts[1] = 0xf1;
    adts[2] = profile << 6 | sample_idx << 2 | 0 | 0;
    adts[3] = channels << 6 | 0000 | 00;
    adts[6] = 0xfc;
    
    AudioStreamBasicDescription asbd = {0};
    asbd.mSampleRate = 44100;
    asbd.mChannelsPerFrame = channels;
    asbd.mFormatID = kAudioFormatMPEG4AAC;
    
    dispatch_queue_t disqueue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    AudioQueueNewOutputWithDispatchQueue(&queue, &asbd, 0, disqueue, ^(AudioQueueRef  _Nonnull inAQ, AudioQueueBufferRef  _Nonnull inBuffer) {
        
        inBuffer->mAudioDataByteSize = 0;

        pthread_mutex_lock(&self->lock);
        pthread_cond_signal(&self->cond);
        pthread_mutex_unlock(&self->lock);
    });

    for (int i = 0; i < sizeof(bufArray) /sizeof(AudioQueueBufferRef); i++) {
        AudioQueueBufferRef buf = NULL;
        AudioQueueAllocateBuffer(queue, 400, &buf);
        buf->mUserData = (__bridge void *)self;
        bufArray[i] = buf;
    }
    AudioQueueStart(queue, NULL);
}

-(void)decode:(void *)audioData size:(uint16_t)size{
    
    AudioQueueBufferRef buf = [self getReuseBuffer];

    if (buf == NULL) {
        pthread_mutex_lock(&lock);
        pthread_cond_wait(&cond, &lock);
        pthread_mutex_unlock(&lock);
        buf = [self getReuseBuffer];
        while (buf == NULL) {
            buf = [self getReuseBuffer];
        }
    }
    
    uint16_t full_size = 7 + size - 2;
    
    adts[4] = full_size >> 3;
    adts[5] = full_size << 5 | 0x1f;

    memcpy(buf->mAudioData, adts, 7);
    memcpy(buf->mAudioData + 7, audioData + 2, size - 2);
    buf->mAudioDataByteSize = 7 + size - 2;
    
    AudioStreamPacketDescription desc = {0};
    desc.mStartOffset = 7;
    desc.mDataByteSize = size - 2;
    desc.mVariableFramesInPacket = 0;
    AudioQueueEnqueueBuffer(queue, buf, 1, &desc);
}

-(AudioQueueBufferRef)getReuseBuffer{
    
    AudioQueueBufferRef buf = NULL;
    
    for (int i = 0; i < sizeof(bufArray) /sizeof(AudioQueueBufferRef); i++) {
        if(bufArray[i]->mAudioDataByteSize == 0){
            buf = bufArray[i];
            break;
        }
    }
    return buf;
}

-(void)dispose{
    AudioQueueStop(queue, YES);
    AudioQueueDispose(queue, YES);
    pthread_cond_destroy(&cond);
    pthread_mutex_destroy(&lock);
    queue = NULL;
}

@end
