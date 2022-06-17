//
//  WatchLiveStreamController.m
//  Folder
//
//  Created by chen on 2022/5/24.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "WatchLiveStreamController.h"
#import "rtmp.h"
#import "OkHttp.h"
#import "AudioDecoder.h"
#import "VideoDecoder.h"
#import <AVKit/AVKit.h>
#import <pthread.h>
#import <libksygpulive/KSYGPUStreamerKit.h>
#import <libksygpulive/libksygpulive.h>

@interface WatchLiveStreamController ()<VideoDecoderDelegate>
{
    PILI_RTMP *r;
    AVSampleBufferDisplayLayer *layer;
    dispatch_queue_t video_queue;
    dispatch_queue_t audio_queue;
    
    pthread_cond_t cond;
    pthread_mutex_t lock;
    KSYMoviePlayerController *_player;
    
}

@property (nonatomic, strong) AudioDecoder *audioDecoder;
@property (nonatomic, strong) VideoDecoder *videoDecoder;
@property (weak, nonatomic) IBOutlet UIImageView *imageview;

@end

@implementation WatchLiveStreamController

- (void)viewDidLoad2 {
    [super viewDidLoad];
    
    pthread_cond_init(&cond, 0);
    pthread_mutex_init(&lock, 0);
    
    video_queue = dispatch_queue_create("video_queue", DISPATCH_QUEUE_CONCURRENT);
    audio_queue = dispatch_queue_create("audio_queue", DISPATCH_QUEUE_CONCURRENT);

    layer = [[AVSampleBufferDisplayLayer alloc]init];
    layer.frame = UIScreen.mainScreen.bounds;
    layer.backgroundColor = [UIColor blackColor].CGColor;
    layer.videoGravity = AVLayerVideoGravityResizeAspect;
    layer.opaque = YES;
    [self.view.layer insertSublayer:layer atIndex:0];
    
    CMTimebaseRef timebase = layer.timebase;
    CMTimebaseCreateWithSourceClock(kCFAllocatorDefault, CMClockGetHostTimeClock(), &timebase);
    
    dispatch_async(video_queue, ^{
        [self setup];
    });
}

- (void)viewDidLoad {
    
    [super viewDidLoad];
    [self ksy];
}

-(void)ksy{
      UIView *_videoView;
      _videoView = [[UIView alloc] init];
      _videoView.frame = CGRectMake( 0, 0,  self.view.bounds.size.width,  self.view.bounds.size.height);
    
      _player = [[KSYMoviePlayerController alloc] initWithContentURL: [NSURL URLWithString:@"rtmp://192.168.0.101:1935/qq?test/ww"]];

      [_player.view setFrame: _videoView.bounds];  // player's frame must match parent's
      [_videoView addSubview: _player.view];
      _videoView.autoresizesSubviews = TRUE;
      _player.view.autoresizingMask = UIViewAutoresizingFlexibleWidth|UIViewAutoresizingFlexibleHeight;

      [_player prepareToPlay];
    
    [self.view addSubview:_videoView];
}

-(void)setup{
    r = PILI_RTMP_Alloc();
    PILI_RTMP_Init(r);

    PILI_RTMP_SetupURL(r, "rtmp://192.168.0.101/qq?test/ww", NULL);
    if (PILI_RTMP_Connect(r, NULL, NULL) == false) {
        return;
    }
    
    if (PILI_RTMP_ConnectStream(r, 0, NULL) == false) {
        return;
    }
    
    r->m_userData = (__bridge void *)self;
    r->videoAudioCallback = VideoAudioCallback;

    PILI_RTMPPacket pkt = {0};
    while (PILI_RTMP_IsConnected(r) && PILI_RTMP_ReadPacket(r, &pkt)) {
        
        if (RTMPPacket_IsReady(&pkt)) { //todo pkt.m_body == null
            
            if (pkt.m_packetType == RTMP_PACKET_TYPE_AUDIO ||
                pkt.m_packetType == RTMP_PACKET_TYPE_VIDEO)
            {
                PILI_RTMP_ClientPacket(r, &pkt);
                PILI_RTMPPacket_Free(&pkt);
            }
        }
    }
}

static void VideoAudioCallback(PILI_RTMP *r, const PILI_RTMPPacket *pkt){

    WatchLiveStreamController *vc = (__bridge WatchLiveStreamController *)r->m_userData;
    
    if (pkt->m_packetType == RTMP_PACKET_TYPE_AUDIO)
    {
        if (vc.audioDecoder == nil) {
            vc.audioDecoder = [[AudioDecoder alloc]initWithBytes:pkt->m_body];
        }
        //[vc.audioDecoder decode:pkt->m_body size:pkt->m_nBodySize];
    }
    else if (pkt->m_packetType == RTMP_PACKET_TYPE_VIDEO)
    {
        char *body = pkt->m_body;
        if (body[0] == 0x17 && body[1] == 0x0)
        {
            vc.videoDecoder = [[VideoDecoder alloc]initWithBytes:body];
            vc.videoDecoder.delegate = vc;
        }
        else if (body[1] == 0x1)
        {
            [vc.videoDecoder decode:pkt->m_body size:pkt->m_nBodySize];
        }
    }
}

-(void)didDecodeFrame:(CMSampleBufferRef)sampleBuffer{
//    NSLog(@"--- --  didDecodeFrame: %@ --- : ",NSThread.currentThread);
    [self->layer enqueueSampleBuffer:sampleBuffer];
}

@end
