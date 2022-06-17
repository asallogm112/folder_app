//
//  RtmpPublishClient.m
//  Folder
//
//  Created by chen on 2022/5/19.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "RtmpPublishClient.h"
#import "rtmp.h"
#import "log.h"
#import "AVFrame.h"
#import "Utils.h"
#import "UserEntity.h"

@interface RtmpPublishClient ()
{
    PILI_RTMP *r;
    bool _send_audio_header;
    bool _send_video_header;
}

@end

@implementation RtmpPublishClient

-(instancetype)initWithHost:(NSString *)host{
    self = [super init];
    if (self) {
        [self setup:host];
    }
    return self;
}

-(void)setup:(NSString *)host{

    r = PILI_RTMP_Alloc();
    PILI_RTMP_Init(r);
    
    //--- ts nonce user_id ---
    NSString *ts = [NSString stringWithFormat:@"%.0f",[[NSDate new] timeIntervalSince1970]];
    NSString *nonce = [Utils randomStringId];
    NSString *all_params = [NSString stringWithFormat:@"ts=%@&nonce=%@&user_id=%@",ts,nonce,UserEntity.sharedUser.user_id];
    NSString *token = [Utils encrypt:all_params];
    
    NSString *app = [Utils randomStringId:1];
    NSString *stream = [Utils randomStringId:1];
    
    NSString *tcUrl = @"rtmp://";
    tcUrl = [tcUrl stringByAppendingFormat:@"%@/%@",host,app];
    tcUrl = [tcUrl stringByAppendingFormat:@"?ts=%@&nonce=%@&token=%@",ts,nonce,token];
    
    char *c_app = malloc(app.length);
    memcpy(c_app, app.UTF8String, app.length);
    
    char *c_stream = malloc(stream.length);
    memcpy(c_stream, stream.UTF8String, stream.length);
    
    char *c_tcUrl = malloc(tcUrl.length);
    memcpy(c_tcUrl, tcUrl.UTF8String, tcUrl.length);
    
    PILI_RTMP_LNK link = r->Link;
    
    link.hostname.av_len = (int)host.length;
    link.hostname.av_val = (char *)host.UTF8String;
    
    link.app.av_val = c_app;
    link.app.av_len = (int)app.length;
    
    link.playpath.av_len = (int)stream.length;
    link.playpath.av_val = c_stream;

    link.tcUrl.av_len = (int)tcUrl.length;
    link.tcUrl.av_val = c_tcUrl;
    
    link.pageUrl.av_len = (int)host.length;;
    link.pageUrl.av_val = (char *)host.UTF8String;
    
    link.port = 1935;
    link.protocol = RTMP_PROTOCOL_RTMP;
    
    r->Link = link;
    PILI_RTMP_EnableWrite(r);//publish
}

-(BOOL)connect_to_rtmp{
    
    if (PILI_RTMP_Connect(r, NULL, NULL) == false) {
        [self disconnect];
        return false;
    }
    
    if (PILI_RTMP_ConnectStream(r, 0, NULL) == false) {
        [self disconnect];
        return false;
    }
    
    if (PILI_RTMP_IsConnected(r) == false) {
        [self disconnect];
        return false;
    }
    return true;
}

-(void)sendAudio:(AVFrame *)frame{
    if (_send_audio_header == NO) {
        _send_audio_header = YES;
        [self sendAudioHeader:frame];
    }else{
        [self sendAudioData:frame];
    }
}

-(void)sendVideo:(AVFrame *)frame{
    if (r == NULL || !PILI_RTMP_IsConnected(r)) {
        return;
    }
    if (_send_video_header == NO) {
        _send_video_header = YES;
        [self sendVideoHeader:frame];
    }else{
        [self sendVideoData:frame];
    }
}

-(void)sendAudioHeader:(AVFrame *)frame{
    
    char *body = malloc(5);
    int i = 0;
    
    body[i++] = 0xAF;
    body[i++] = 0x00;
    
    body[i++] = 0x12;
    body[i++] = 0x08; //channel 2 : 0x10, channel 1: 0x08
    
    NSData *data = [NSData dataWithBytes:body length:i];
    frame.data = data;
    
    [self sendPacket:RTMP_PACKET_TYPE_AUDIO frame:frame];
    
    free(body);
}

-(void)sendAudioData:(AVFrame *)frame{
    
    char *body = malloc(frame.data.length + 2);

    int i = 0;
    body[i++] = 0xAF;
    body[i++] = 0x01;
    
    memcpy(&body[i], frame.data.bytes, frame.data.length);
    i += frame.data.length;
    
    NSData *data = [NSData dataWithBytes:body length:i];
    frame.data = data;
    
    [self sendPacket:RTMP_PACKET_TYPE_AUDIO frame:frame];
    
    free(body);
}

-(void)sendVideoHeader:(AVFrame *)frame{
    
    char *sps = (char *)frame.sps.bytes;
    
    char *body = malloc(50);
    
    int i = 0;
    body[i++] = 0x17;
    body[i++] = 0x00;

    body[i++] = 0x00;
    body[i++] = 0x00;
    body[i++] = 0x00;

    body[i++] = 0x01;
    body[i++] = sps[1];
    body[i++] = sps[2];
    body[i++] = sps[3];
    body[i++] = 0xff;

    /*sps*/
    body[i++] = 0xe1;
    body[i++] = frame.sps.length >> 8;
    body[i++] = frame.sps.length >> 0;
    memcpy(&body[i], frame.sps.bytes, frame.sps.length);
    i += frame.sps.length;

    /*pps*/
    body[i++] = 0x01;
    body[i++] = frame.pps.length >> 8;
    body[i++] = frame.pps.length >> 0;
    memcpy(&body[i], frame.pps.bytes, frame.pps.length);
    i += frame.pps.length;
    
    NSData *data = [NSData dataWithBytes:body length:i];
    frame.data = data;
    [self sendPacket:RTMP_PACKET_TYPE_VIDEO frame:frame];
    
    free(body);
}

-(void)sendVideoData:(AVFrame *)frame{
    
    char *body = malloc(frame.data.length + 20);
    
    int i = 0;
    
    if (frame.keyframe) {
        body[i++] = 0x17; //1:i 7:avc
    }else{
        body[i++] = 0x27; //2:p 7:avc
    }
    
    body[i++] = 0x01;
    
    body[i++] = 0x00; //compsition time
    body[i++] = 0x00;
    body[i++] = 0x00;
    
    body[i++] = frame.data.length >> 24;
    body[i++] = frame.data.length >> 16;
    body[i++] = frame.data.length >> 8;
    body[i++] = frame.data.length >> 0;
    
    memcpy(&body[i], frame.data.bytes, frame.data.length);
    i += frame.data.length;
    
    NSData *data = [NSData dataWithBytes:body length:i];
    frame.data = data;
    
    [self sendPacket:RTMP_PACKET_TYPE_VIDEO frame:frame];
    
    free(body); //todo  exc bad address
}

-(void)sendPacket:(int)packetType frame:(AVFrame *)frame{
    
    PILI_RTMPPacket pkt = {0};
    PILI_RTMPPacket_Alloc(&pkt, (int)frame.data.length);
    
    pkt.m_headerType = RTMP_PACKET_SIZE_LARGE;     //2 bit
    pkt.m_nChannel = 0x04; //6 bit
    
    pkt.m_nTimeStamp = frame.timestamp;            //3 byte
    pkt.m_nBodySize = (uint32_t)frame.data.length; //3 byte
    pkt.m_packetType = packetType;                 //1 byte
    pkt.m_nInfoField2 = r->m_stream_id;            //4 byte

    memcpy(pkt.m_body, frame.data.bytes, frame.data.length);
    
    if (r && PILI_RTMP_IsConnected(r)) {
        PILI_RTMP_SendPacket(r, &pkt, 0, NULL);
    }
    PILI_RTMPPacket_Free(&pkt);
}

-(void)disconnect{
    if (r) {
        PILI_RTMP_Close(r, nil);
        PILI_RTMP_Free(r);
        r = NULL;
    }
}

-(void)dealloc{
    [self disconnect];
}
@end
