//
//  IMClient.m
//  NettyTest
//
//  Created by chen on 2019/12/21.
//  Copyright © 2019 CJ. All rights reserved.
//

#import "IMClient.h"
#import <GCDAsyncSocket.h>
#import <MJExtension.h>
#import "Utils.h"
#import <UIKit/UIKit.h>
#import "UserEntity.h"
#import "DBTool.h"
#import <AFNetworking.h>
#import "ChatSession.h"
 
@interface IMClient()<GCDAsyncSocketDelegate>
 
@property (nonatomic, strong) GCDAsyncSocket *socket;
@property (nonatomic, strong) NSString *host;
@property (nonatomic, assign) uint16_t port;
@property (nonatomic, strong) NSTimer *beatTimer;//心跳定时器
@property (nonatomic, strong) NSTimer *connectTimer;//断开之后, 重连定时器
@property (nonatomic, strong) NSMutableData *bufferData; //todo 处理->半包,粘包
@property (nonatomic, strong) NSMutableSet *delegates;//delegates

@property (nonatomic, strong) NSMutableDictionary *failedMsgDic;
@property (nonatomic, strong) NSMutableDictionary *msgTypesDic;
@end

@implementation IMClient
 
+(instancetype)sharedClient{
    static dispatch_once_t onceToken;
    static IMClient *instance;
    dispatch_once(&onceToken, ^{
        instance=[[self alloc]init];
        [instance initialize];
    });
    return instance;
}

-(void)initialize{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(willEnterForeground) name:UIApplicationWillEnterForegroundNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(didEnterBackground)
        name:UIApplicationDidEnterBackgroundNotification object:nil];
    
    self.socket = [[GCDAsyncSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
    self.socket.autoDisconnectOnClosedReadStream = YES;
    self.host = @"192.168.0.101";//家
//    self.host = @"1.15.178.239"; //app rtmp
//    self.host = @"42.192.126.232"; //es redis im
    self.port = 443;

    self.msgTypesDic = [NSMutableDictionary new];
    [self.msgTypesDic addEntriesFromDictionary:@{@(MsgType_Text):[ChatPacket_Text class]}];
    [self.msgTypesDic addEntriesFromDictionary:@{@(MsgType_Image):[ChatPacket_Image class]}];
    [self.msgTypesDic addEntriesFromDictionary:@{@(MsgType_Audio):[ChatPacket_Audio class]}];
    [self.msgTypesDic addEntriesFromDictionary:@{@(MsgType_Video):[ChatPacket_Video class]}];
    [self.msgTypesDic addEntriesFromDictionary:@{@(MsgType_Location):[ChatPacket_Location class]}];
    [self.msgTypesDic addEntriesFromDictionary:@{@(MsgType_Goods):[ChatPacket_Goods class]}];

    self.bufferData = [NSMutableData new];
    self.delegates = [NSMutableSet new];
    
    [self connectToServer];
    
    [[AFNetworkReachabilityManager sharedManager] setReachabilityStatusChangeBlock:^(AFNetworkReachabilityStatus status) {
        
        dispatch_queue_t queue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)), queue, ^{
            if (status > AFNetworkReachabilityStatusNotReachable) {
                [self connectToServer];
            } 
        });
    }];
    [[AFNetworkReachabilityManager sharedManager] startMonitoring];
}
  
#pragma mark --连接netty服务器
-(void)connectToServer{
    //未登录 || 已经连接 -> 不连接netty
    if (UserEntity.isLogin == NO || self.socket.isConnected || self.connectionState >= ConnectionState_Connecting){
        return;
    }
    self.connectionState = ConnectionState_Connecting;
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        
        //如果是正在连接中.. isDisconnected返回NO, 为防止之前信号不好,处在连接状态,
        //=>切换好的信号状态 ,无法连接服务器,=>手动断开
        [self.socket disconnect];
        [self.socket connectToHost:self.host onPort:self.port withTimeout:ConnectingTimeoutInterval error:NULL];
    });
}

- (void)socket:(GCDAsyncSocket *)sock didConnectToHost:(NSString *)host port:(uint16_t)port{
    
    self.connectionState = ConnectionState_Connected;
    
    if (self.beatTimer) {
        [self.beatTimer invalidate];
        self.beatTimer = nil;
    }
    if (self.connectTimer) {
        [self.connectTimer invalidate];
        self.connectTimer = nil;
    }
    
    self.beatTimer = [NSTimer scheduledTimerWithTimeInterval:HeartBeatTimeInterval target:self selector:@selector(sendHeartBeatPacket) userInfo:nil repeats:YES];
     
    [self loginToServer]; //登录, 保存user到map里
    [self.socket readDataWithTimeout:-1 tag:-1];
}

- (void)socketDidDisconnect:(GCDAsyncSocket *)sock withError:(nullable NSError *)err{
    
    if (self.connectionState == ConnectionState_Disconnect) {
        return;
    }
    self.connectionState = ConnectionState_Disconnect;

    [_bufferData resetBytesInRange:NSMakeRange(0, self.bufferData.length)];

    if (self.beatTimer) {
        [self.beatTimer invalidate];
        self.beatTimer = nil;
    }
    if (self.connectTimer) {
        [self.connectTimer invalidate];
        self.connectTimer = nil;
    }
    self.connectTimer = [NSTimer scheduledTimerWithTimeInterval:HeartBeatTimeInterval target:self selector:@selector(connectToServer) userInfo:nil repeats:YES];
}
 
#pragma mark -should timeout
-(NSTimeInterval)socket:(GCDAsyncSocket *)sock shouldTimeoutReadWithTag:(long)tag elapsed:(NSTimeInterval)elapsed bytesDone:(NSUInteger)length{
    
    if (self.connectionState == ConnectionState_Connected) {
        if (elapsed >= ConnectingTimeoutInterval) { //前前后后加起来 > 60s
            [self.bufferData replaceBytesInRange:NSMakeRange(0, self.bufferData.length) withBytes:NULL length:0];
            return -1;
        }
        return ConnectingTimeoutInterval;
    }else{
        return -1;
    }
}

- (NSTimeInterval)socket:(GCDAsyncSocket *)sock shouldTimeoutWriteWithTag:(long)tag elapsed:(NSTimeInterval)elapsed bytesDone:(NSUInteger)length{
    
    if (self.connectionState == ConnectionState_Connected) {
        if (elapsed >= ConnectingTimeoutInterval) { //前前后后加起来 > timeout
            
            NSString *msg_id = [NSString stringWithFormat:@"%ld",tag];
            BasePacket *packet = [self.failedMsgDic objectForKey:msg_id];
            
            [self notifyDelegates:packet packetType:packet.packet_type];
            return -1;
        }
        return ConnectingTimeoutInterval;
    }else{
        return -1;
    }
}

- (void)socket:(GCDAsyncSocket *)socket didWriteDataWithTag:(long)tag{
    
    NSString *msg_id = [NSString stringWithFormat:@"%ld",tag];
    [self.failedMsgDic removeObjectForKey:msg_id];
}

#pragma mark //登录,保存到 netty , 该channel的id id <=> user ,保存user到map里
-(void)loginToServer{
    LoginPacket *login_packet = [[LoginPacket alloc]init];
    login_packet.user_id = UserEntity.sharedUser.user_id;
    [self writeDataToSocket:login_packet];
}

-(void)sendHeartBeatPacket{
    [self writeDataToSocket:[HeartBeatPacket new]];
}

-(void)sendPacket:(BasePacket *)msg{
    if (msg.packet_type > PacketType_Login) {
        NSString *msg_id = [NSString stringWithFormat:@"%d",msg.msg_id];
        [self.failedMsgDic setValue:msg forKey:msg_id];
    }
    
    [self writeDataToSocket:msg];
    if ([msg isKindOfClass:[ChatPacket class]]) {
        if (msg.packet_type != PacketType_Live) { //exclude live
            [self insert_msg_to_db:(ChatPacket *)msg];
        }
    }
}

#pragma mark -methods 发送-已接收-消息回执
-(void)sendMsgReceipt:(ChatPacket *)msg {
    
    ReceiptPacket *receipt = [[ReceiptPacket alloc]init];
    receipt.msg_id = msg.msg_id;
    receipt.sender_id = msg.sender_id;
    receipt.receiver_id = msg.receiver_id;
    receipt.msg_status = msg.msg_status; //MsgStatus_Received or read;
    [self writeDataToSocket:receipt];
}

//业务处理 - 操作 - sqlite数据库 -缓存
-(void)insert_msg_to_db:(ChatPacket *)msg{
    
    NSString *dui_fang_id; //对方ID
    
    if ([msg.sender_id isEqualToString:UserEntity.sharedUser.user_id]) { //自己发送的
        dui_fang_id = msg.receiver_id;
    }else{
        dui_fang_id = msg.sender_id;
    }
    
    ChatSession *last_msg = [DBTool chat_session_with:dui_fang_id];
    int interval = msg.create_timestamp - last_msg.create_timestamp;
    
    if (interval > 60 * 5 || last_msg == nil) { //超过 5 分钟 或者 是第一条消息 => 插入时间cell
        ChatPacket *time_msg = [[ChatPacket alloc]init];
        time_msg.msg_type = MsgType_Time;
        time_msg.sender_id = msg.sender_id;
        time_msg.receiver_id = msg.receiver_id;
        time_msg.create_timestamp = msg.create_timestamp;
        [DBTool insertMsg:time_msg]; //插入时间cell
    }
    
    [DBTool insertMsg:msg];
    ChatSession *session = [ChatSession mj_objectWithKeyValues:msg.mj_keyValues];
    [DBTool updateSession:session]; //更新 or 插入 session表 ,最新一条记录
}

-(BOOL)addDelegate:(id<IMClientDelegate>)delegate{
    [self connectToServer];
    //防止重复添加
    if ([self.delegates containsObject:delegate] == NO){
        [self.delegates addObject:delegate];
        return YES;
    }
    return NO;
}

-(void)removeDelegate:(id<IMClientDelegate>)delegate{
    [self.delegates removeObject:delegate];
}

//[socket writeData:]
-(void)writeDataToSocket:(BasePacket *)packet{
    
    if (self.connectionState == ConnectionState_Disconnect) {
        [self connectToServer];

        ReceiptPacket *receipt = [ReceiptPacket mj_objectWithKeyValues:packet];
        receipt.msg_status = MsgStatus_Failed;
        if (packet.packet_type == PacketType_Chat) {
            [DBTool updateMsgStatus:receipt];
        }
        [self notifyDelegates:receipt packetType:PacketType_Receipt]; //发送失败,更新本地 list
        return;
    }
    
    NSMutableData *data = [NSMutableData data];
    
    NSUInteger length = packet.mj_JSONData.length;
    
    int i = 0;
    char bytes[5] = {0};

    bytes[i++] = packet.packet_type;
    bytes[i++] = length >> 8;
    bytes[i++] = length >> 0;
    
    if (packet.packet_type == PacketType_Chat ||
        packet.packet_type == PacketType_Live ||
        packet.packet_type == PacketType_Forward)
    {
        length += 1;
        bytes[1] = length >> 8;
        bytes[2] = length >> 0;
        bytes[i++] = packet.msg_type;
    }
    [data appendBytes:bytes length:i];
    [data appendData:packet.mj_JSONData];
    
    [self.socket writeData:data withTimeout:ConnectingTimeoutInterval tag:packet.msg_id];
    [self.socket readDataWithTimeout:-1 tag:-1];
}

- (void)socket:(GCDAsyncSocket *)socket didReadData:(NSData *)data withTag:(long)tag{
        
    [self.bufferData appendData:data];
    
    while (self.bufferData.length > 0) {
        
        char *ptr = (char *)_bufferData.bytes; //todo 2022-07-15
        
        int pkt_type = ptr[0];
        UInt8 a = ptr[1];
        UInt8 b = ptr[2];
        int length = a << 8 | b;
        
        if (pkt_type == PacketType_Receipt) {
            [self.bufferData replaceBytesInRange:NSMakeRange(0, 3) withBytes:NULL length:0];

            NSData *data = [self.bufferData subdataWithRange:NSMakeRange(0, length)];
            NSString *json = [[NSString alloc]initWithData:data encoding:NSUTF8StringEncoding];

            ReceiptPacket *pkt = [ReceiptPacket mj_objectWithKeyValues:json];
            [DBTool updateMsgStatus:pkt]; //更新本地消息 msg_status

            [self notifyDelegates:pkt packetType:PacketType_Receipt];            
        }
        else if (pkt_type == PacketType_Chat ||
                 pkt_type == PacketType_Live ||
                 pkt_type == PacketType_Forward)
        {
            
            NSLog(@"=== == receive pkt type : %d --- : ",pkt_type);
            
            int msg_type = ptr[3];
            length = length - 1;
            
            [_bufferData replaceBytesInRange:NSMakeRange(0, 4) withBytes:NULL length:0];
            
            Class clazz = [self.msgTypesDic objectForKey:@(msg_type)];
            
            NSData *data = [self.bufferData subdataWithRange:NSMakeRange(0, length)];
            
            NSString *json = [[NSString alloc]initWithData:data encoding:NSUTF8StringEncoding];
            
            ChatPacket *pkt = [clazz mj_objectWithKeyValues:json];
                                    
            if (pkt_type == PacketType_Chat || pkt_type == PacketType_Forward) {
                //给服务器发送回执,删除数据库 -缓存 (msg_id + sender_id + receiver_id)
                pkt.msg_status = MsgStatus_Received;
                [self sendMsgReceipt:(ChatPacket *)pkt];
                [self insert_msg_to_db:(ChatPacket *)pkt];
            }
            [self notifyDelegates:pkt packetType:PacketType_Chat];
        }else{
            [_bufferData replaceBytesInRange:NSMakeRange(0, _bufferData.length) withBytes:NULL length:0];
        }
        
        if (length <= _bufferData.length) {
            [_bufferData replaceBytesInRange:NSMakeRange(0, length) withBytes:NULL length:0];
        }else{
            [_bufferData replaceBytesInRange:NSMakeRange(0, _bufferData.length) withBytes:NULL length:0];
        }
    }
    
    [self.socket readDataWithTimeout:-1 tag:-1]; //继续监听TCP
}

-(void)notifyDelegates:(BasePacket *)packet packetType:(PacketType)packetType{
    
    if (packet) {
        for (id delegate in _delegates) {
            if (delegate && [delegate respondsToSelector:@selector(didReceivePacket:packetType:)]) {
                [delegate didReceivePacket:packet packetType:packetType];
            }
        }
    }
}

-(void)willEnterForeground {
    [self connectToServer];
}

-(void)didEnterBackground {
    if (self.beatTimer) {
        [self.beatTimer invalidate];
        self.beatTimer = nil;
    }
    if (self.connectTimer) {
        [self.connectTimer invalidate];
        self.connectTimer = nil;
    }
    [self.socket disconnect]; //主动断开(same as微信),走APNs
}
@end
