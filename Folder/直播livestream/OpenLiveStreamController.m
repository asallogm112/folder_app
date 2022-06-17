//
//  OpenLiveStreamController.m
//  Folder
//
//  Created by chen on 2022/5/13.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "OpenLiveStreamController.h"
#import "AudioSource.h"
#import "VideoSource.h"
#import "RtmpPublishClient.h"
#import "OkHttp.h"

@interface OpenLiveStreamController ()<AVFrameDelegate>
{
    bool _socketSending;
    dispatch_semaphore_t lock;

    dispatch_queue_t rtmp_queue;
    uint32_t relative_timestamp;
}

@property (nonatomic, strong) RtmpPublishClient *rtmp;
@property (nonatomic, strong) AudioSource *audioSource;
@property (nonatomic, strong) VideoSource *videoSource;

@property (nonatomic, strong) NSMutableArray *frameArray;
@end

@implementation OpenLiveStreamController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    lock = dispatch_semaphore_create(1);
    
    rtmp_queue = dispatch_queue_create("rtmp_queue", 0);
    
    NSString *host = @"192.168.0.101";
    
    self.rtmp = [[RtmpPublishClient alloc]initWithHost:host];
    
    AudioSource *audioSource = [[AudioSource alloc]init];
    audioSource.delegate = self;
    self.audioSource = audioSource;

    VideoSource *videoSource = [[VideoSource alloc]initWithView:self.view];
    videoSource.delegate = self;
    self.videoSource = videoSource;
}

- (IBAction)start_live:(UIButton *)sender {
    UIApplication.sharedApplication.idleTimerDisabled = YES;
    
    [sender setTitle:@"结束直播" forState:(UIControlStateNormal)];
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        if([self.rtmp connect_to_rtmp]){
            [self.videoSource startRunning];
            [self.audioSource startRunning];
        }
    });
}

-(void)didEncodeAudio:(AVFrame *)frame{
    if (relative_timestamp == 0) {
        relative_timestamp = CACurrentMediaTime() * 1000;
    }
    
    dispatch_semaphore_wait(lock, DISPATCH_TIME_FOREVER);
    frame.timestamp = CACurrentMediaTime() * 1000 - relative_timestamp;
    [self.frameArray addObject:frame];
    dispatch_semaphore_signal(lock);
    
    [self sendPacket];
}

-(void)didEncodeVideo:(AVFrame *)frame{
    
    if (relative_timestamp == 0) {
        relative_timestamp = frame.timestamp;
    }
    
    dispatch_semaphore_wait(lock, DISPATCH_TIME_FOREVER);
    frame.timestamp -= relative_timestamp;
    [self.frameArray addObject:frame];
    dispatch_semaphore_signal(lock);
    
    [self sendPacket];
}

-(void)sendPacket{
    dispatch_async(rtmp_queue, ^{
        
        if (self->_socketSending == NO) {
            self->_socketSending = YES;

            dispatch_semaphore_wait(self->lock, DISPATCH_TIME_FOREVER);
            AVFrame *f = self.frameArray.firstObject;
            [self.frameArray removeObject:f];
            dispatch_semaphore_signal(self->lock);

            if (f.sps) {
                [self.rtmp sendVideo:f];
            }
            else{
                [self.rtmp sendAudio:f];
            }
            self->_socketSending = NO;
        }
    });
}

-(NSMutableArray *)frameArray{
    if (_frameArray == nil) {
        _frameArray = [NSMutableArray new];
    }
    return _frameArray;
}

- (IBAction)dismiss_vc:(UIButton *)sender {
    
    [self dismissViewControllerAnimated:YES completion:nil];
    [self.navigationController popViewControllerAnimated:YES];
}

-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    
    [self.audioSource startRunning];
    [self.videoSource startRunning];
    [self.rtmp disconnect];
    
    self.rtmp = NULL;
    self.audioSource = NULL;
    self.videoSource = NULL;
}
@end
