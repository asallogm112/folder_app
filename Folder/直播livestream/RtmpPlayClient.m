//
//  RtmpPlayClient.m
//  Folder
//
//  Created by chen on 2022/6/7.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "RtmpPlayClient.h"
#import "Utils.h"
#import "UserEntity.h"
#import "rtmp.h"
#import "AudioDecoder.h"
#import "VideoDecoder.h"

@interface RtmpPlayClient ()<VideoDecoderDelegate>
{
    PILI_RTMP *r;
}

@property (nonatomic, strong) AudioDecoder *audioDecoder;
@property (nonatomic, strong) VideoDecoder *videoDecoder;
@property (nonatomic, assign) bool isRunning;
@end

@implementation RtmpPlayClient

-(void)setup:(NSString *)host app:(NSString *)app stream:(NSString *)stream{
    
    if (r) {
        PILI_RTMP_Close(r, NULL);
        PILI_RTMP_Free(r);
        r = NULL;
    }
    r = PILI_RTMP_Alloc();
    PILI_RTMP_Init(r);
    
    NSString *ts = [NSString stringWithFormat:@"%.0f",[[NSDate new] timeIntervalSince1970]];
    NSString *nonce = [Utils randomStringId];
    NSString *all_params = [NSString stringWithFormat:@"ts=%@&nonce=%@&user_id=%@",ts,nonce,UserEntity.sharedUser.user_id];
    NSString *token = [Utils encrypt:all_params];
    
    NSString *tcUrl = [NSString stringWithFormat:@"rtmp://%@/%@?ts=%@&nonce=%@&token=%@"
                            ,host,app,ts,nonce,token];
    
    char *c_app = malloc(app.length);
    memcpy(c_app, app.UTF8String, app.length);
    
    char *c_stream = malloc(stream.length);
    memcpy(c_stream, stream.UTF8String, stream.length);
    
    PILI_RTMP_LNK link = r->Link;
    
    link.hostname.av_len = (int)host.length;
    link.hostname.av_val = (char *)host.UTF8String;
    
    link.app.av_len = (int)app.length;
    link.app.av_val = (char *)app.UTF8String;
    
    link.playpath.av_len = (int)stream.length;
    link.playpath.av_val = (char *)stream.UTF8String;
    
    link.tcUrl.av_len = (int)tcUrl.length;
    link.tcUrl.av_val = (char *)tcUrl.UTF8String;
    
    link.port = 1935;
    link.protocol = RTMP_PROTOCOL_RTMP;
    link.timeout = 5;
    link.send_timeout = 5;
    r->Link = link;
}

-(BOOL)startPlaying:(NSDictionary *)dic{
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        [self _startPlaying:dic];
    });
    return YES;
}

-(BOOL)_startPlaying:(NSDictionary *)dic{

    [self setup:dic[@"host"] app:dic[@"app"] stream:dic[@"stream"]];
    
    if (!PILI_RTMP_Connect(r, NULL, NULL)) {
        return false;
    }
    
    if (!PILI_RTMP_ConnectStream(r, 0, NULL)) {
        return false;
    }
    
    r->m_userData = (__bridge void *)self;
    r->videoAudioCallback = VideoAudioCallback;
    
    self.isRunning = YES;
    PILI_RTMPPacket pkt = {0};
    while (self.isRunning && PILI_RTMP_IsConnected(r) && PILI_RTMP_ReadPacket2(r, &pkt)) {
        
        //todo pkt.m_body == null
        if (pkt.m_packetType == RTMP_PACKET_TYPE_AUDIO ||
            pkt.m_packetType == RTMP_PACKET_TYPE_VIDEO)
        {
            PILI_RTMP_ClientPacket(r, &pkt);
            PILI_RTMPPacket_Free(&pkt);
        }
    }
    
    if (self.delegate) {
        [self.delegate rtmpDidDisconnect:self];
    }
    return true;
}

-(BOOL)stopPlaying{
    
    r->m_pausing = YES;
    self.isRunning = false;
    [self.audioDecoder dispose];
    [self.videoDecoder dispose];
    self.audioDecoder = NULL;
    self.videoDecoder = NULL;
    
    return YES;
}

static void VideoAudioCallback(PILI_RTMP *r, const PILI_RTMPPacket *pkt){
    
    RtmpPlayClient *this = (__bridge RtmpPlayClient *)r->m_userData;
    
    if(r->m_pausing){
        NSLog(@"--- --  : %@ --- : ",@"m_pausing");
        return;
    }
    
    char *body = pkt->m_body;
    
    if (pkt->m_packetType == RTMP_PACKET_TYPE_AUDIO)
    {
        if (this.audioDecoder == nil) {
            this.audioDecoder = [[AudioDecoder alloc]initWithBytes:pkt->m_body];
        }
        [this.audioDecoder decode:pkt->m_body size:pkt->m_nBodySize];
    }
    else if (pkt->m_packetType == RTMP_PACKET_TYPE_VIDEO)
    {
        if (body[0] == 0x17 && body[1] == 0x00) //video header
        {
            this.videoDecoder = [[VideoDecoder alloc]initWithBytes:body];
            this.videoDecoder.delegate = this;
        }
        else if (body[1] == 0x1)
        {
            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                [this.videoDecoder decode:pkt->m_body size:pkt->m_nBodySize];
            });
        }
    }
}

-(void)didDecodeFrame:(CMSampleBufferRef)sampleBuffer{
    
}
@end
