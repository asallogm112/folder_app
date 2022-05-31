//
//  WatchLiveStreamController.m
//  Folder
//
//  Created by chen on 2022/5/24.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "WatchLiveStreamController.h"
#import "rtmp.h"
#import "HttpClient.h"
#import "AudioDecoder.h"
#import "VideoDecoder.h"
#import <AVKit/AVKit.h>

@interface WatchLiveStreamController ()<VideoDecoderDelegate>
{
    PILI_RTMP *r;
    AVSampleBufferDisplayLayer *layer;
}

@property (nonatomic, strong) AudioDecoder *audioDecoder;
@property (nonatomic, strong) VideoDecoder *videoDecoder;

@end

@implementation WatchLiveStreamController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    layer = [AVSampleBufferDisplayLayer layer];
    layer.frame = UIScreen.mainScreen.bounds;
    layer.backgroundColor = [UIColor redColor].CGColor;
    [self.view.layer addSublayer:layer];
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        [self setup];
    });
}

-(void)setup{
    r = PILI_RTMP_Alloc();
    PILI_RTMP_Init(r);
    
    PILI_RTMP_SetupURL(r, "rtmp://192.168.1.30/qq/ww", NULL);

    if (HttpClient.new.is_at_home) {
        PILI_RTMP_SetupURL(r, @"rtmp://192.168.0.101/qq/ww".UTF8String, NULL); //home
    }

    int code = PILI_RTMP_Connect(r, NULL, NULL);
    if (code < 0) {
        return;
    }
    code = PILI_RTMP_ConnectStream(r, 0, NULL);
    if (code < 0) {
        return;
    }
    
    r->m_userData = (__bridge void *)self;
    r->videoAudioCallback = VideoAudioCallback;
    
    PILI_RTMPPacket pkt = {0};
    while (PILI_RTMP_IsConnected(r) && PILI_RTMP_ReadPacket(r, &pkt)) {
        
        if (RTMPPacket_IsReady(&pkt)) {
            if (!pkt.m_nBodySize){ //todo pkt.m_body == null
                continue;
            }
        }
        PILI_RTMP_ClientPacket(r, &pkt);
        PILI_RTMPPacket_Free(&pkt);
    }
}

static void VideoAudioCallback(void *userData,int pktType, const PILI_RTMPPacket *pkt){
    
    WatchLiveStreamController *vc = (__bridge WatchLiveStreamController *)userData;
    
    if (pktType == RTMP_PACKET_TYPE_AUDIO) {
        [vc.audioDecoder decode:pkt->m_body size:pkt->m_nBodySize];
    }
    else if (pktType == RTMP_PACKET_TYPE_VIDEO){
        char *body = pkt->m_body;
        if (body[0] == 0x17 && body[1] == 0x0) {
            
            int index = 11;
            uint16_t sps_len = (body[index] << 8) | body[index + 1];
            uint8_t *sps = malloc(sps_len);
            memcpy(sps, body + index + 2, sps_len);
            
            index = index + 2 + 1 + sps_len; //0xe1
            uint16_t pps_len = (body[index] << 8) | body[index + 1];
            
            uint8_t *pps = malloc(pps_len);
            memcpy(pps, body + index + 2, pps_len);
            
            const uint8_t *spspps[2] = {sps,pps};
            
            size_t size[2] = {0};
            size[0] = sps_len;
            size[1] = pps_len;
            
            vc.videoDecoder = [[VideoDecoder alloc]initWithData:spspps size:size];
            vc.videoDecoder.delegate = vc;
        }else{
            [vc.videoDecoder decode:pkt->m_body size:pkt->m_nBodySize];
        }
    }
}

-(void)didDecodeFrame:(CMSampleBufferRef)sample{
    [layer enqueueSampleBuffer:sample];
}

-(AudioDecoder *)audioDecoder{
    if (_audioDecoder == nil) {
        _audioDecoder = [[AudioDecoder alloc]init];
    }
    return _audioDecoder;
}
@end
