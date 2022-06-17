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
 
@interface IMClient()<GCDAsyncSocketDelegate>
 
@property (nonatomic, strong) GCDAsyncSocket *socket;
@property (nonatomic, strong) NSString *host;
@property (nonatomic, assign) uint16_t port;
@property (nonatomic, strong) NSMutableArray *delegates;//delegates
@property (nonatomic, strong) NSTimer *beatTimer;//心跳定时器
@property (nonatomic, strong) NSTimer *connectTimer;//断开之后, 重连定时器
@property (nonatomic, strong) NSMutableData *bufferData; //todo 处理->半包,粘包

@property (nonatomic, strong) NSMutableDictionary *failedMsgDic;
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

//初始化
-(void)initialize{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(willEnterForeground) name:UIApplicationWillEnterForegroundNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(didEnterBackground)
        name:UIApplicationDidEnterBackgroundNotification object:nil];
    
    self.delegates = [NSMutableArray new];
    self.socket = [[GCDAsyncSocket alloc] initWithDelegate:self delegateQueue:dispatch_get_main_queue()];
    self.socket.autoDisconnectOnClosedReadStream = YES;
    self.host = @"175.24.190.65";//eip
    self.host = @"192.168.1.100";//company
//    self.host = @"192.168.0.101";//家
    
    if (TARGET_IPHONE_SIMULATOR) {
        self.host = @"127.0.0.1";
    }
    self.port = 5607;
     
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

-(void)willEnterForeground {
    [self connectToServer];
}

-(void)didEnterBackground {
      
    if (self.beatTimer) {
        [self.beatTimer invalidate];
        self.beatTimer = nil;
    }
    [self.socket disconnect]; //主动断开(same as微信),走APNs
}
  
#pragma mark --连接netty服务器
-(void)connectToServer{
    //未登录 || 已经连接 不连接netty
    if (UserEntity.isLogin == NO || self.socket.isConnected || self.connectionState == ConnectionState_Connected){
        return;
    }
    self.connectionState = ConnectionState_Connecting;
    
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        
        //如果是正在连接中.. isDisconnected返回NO, 为防止之前信号不好,处在连接状态, =>切换好的信号状态 ,无法连接服务器,=>手动断开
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
    _bufferData = nil;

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

- (void)socket:(GCDAsyncSocket *)socket didReadData:(NSData *)data withTag:(long)tag{
    
    NSMutableArray *msgArray = [NSMutableArray new];
    
    [_bufferData appendData:data];
    
    while (self.bufferData.length > 4 * 2) { //packet_type + body_length
          
        NSData *packetType_data = [self.bufferData subdataWithRange:NSMakeRange(0, 4)];
        PacketType packetType = [Utils dataToInt:packetType_data];
        
        NSData *body_length_byte = [_bufferData subdataWithRange:NSMakeRange(4, 4)];
        uint32_t bodyLength = [Utils dataToInt:body_length_byte];
        
        if (_bufferData.length >= bodyLength + 4 * 2) {
            
            [self.bufferData replaceBytesInRange:NSMakeRange(0, 4 * 2) withBytes:NULL length:0];
            
            NSData *bodyData = [self.bufferData subdataWithRange:NSMakeRange(0, bodyLength)];
            
            [self.bufferData replaceBytesInRange:NSMakeRange(0, bodyLength) withBytes:NULL length:0];
             
            NSDictionary *json = [NSJSONSerialization JSONObjectWithData:bodyData options:NSJSONReadingMutableLeaves error:nil];
              
            AbstractPacket *packet = nil;
            
            if (packetType == PacketType_Chat) {
                
                packet = [ChatPacket mj_objectWithKeyValues:json];
                packet.msg_status = MsgStatus_Received;
                
                [self sendMsgReceipt:(ChatPacket *)packet]; //给服务器发送回执,删除数据库 -缓存 (msg_id + sender_id + receiver_id)
                [self insert_msg_to_db:(ChatPacket *)packet];
            }
            else if (packetType == PacketType_Receipt) {
                
                packet = [ReceiptPacket mj_objectWithKeyValues:json];
                [DBTool updateMsgStatus:packet]; //更新本地消息 msg_status
            }
            if (packet) {
                [msgArray addObject:packet];
            }
            
        }else{
            break;
        }
    }
    //外部禁止call ->数据库sqlite操作 -所有sqlite全部封装在 -IMClient & DBTool里
    for (AbstractPacket *packet in msgArray) {
        //先操作sqlite , 后通知代理
        [self notifyDelegates:packet packetType:packet.getPacketType];
    }

    [self.socket readDataWithTimeout:-1 tag:-1]; //继续监听TCP
}
 
#pragma mark -should timeout
-(NSTimeInterval)socket:(GCDAsyncSocket *)sock shouldTimeoutReadWithTag:(long)tag elapsed:(NSTimeInterval)elapsed bytesDone:(NSUInteger)length{
    
    if (self.connectionState == ConnectionState_Connected) {
        if (elapsed >= 2 * ConnectingTimeoutInterval) { //前前后后加起来 > 60s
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
        if (elapsed >= 1 * ConnectingTimeoutInterval) { //前前后后加起来 > timeout
            
            NSString *msg_id = [NSString stringWithFormat:@"%ld",tag];
            AbstractPacket *packet = [self.failedMsgDic objectForKey:msg_id];
            
            [self notifyDelegates:packet packetType:packet.getPacketType];
            return -1;
        }
        return ConnectingTimeoutInterval;
    }else{
        return -1;
    }
}

- (void)socket:(GCDAsyncSocket *)sock didWriteDataWithTag:(long)tag{
    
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

-(void)sendMsg:(ChatPacket *)msg{
    if (msg.getPacketType > PacketType_Login) {
        NSString *msg_id = [NSString stringWithFormat:@"%d",msg.msg_id];
        [self.failedMsgDic setValue:msg forKey:msg_id];
    }
    [self writeDataToSocket:msg];
    [self insert_msg_to_db:msg];
}

#pragma mark -methods 发送-已接收-消息回执
-(void)sendMsgReceipt:(ChatPacket *)msg {
    
    ReceiptPacket *receipt = [[ReceiptPacket alloc]init];
    receipt.msg_id = msg.msg_id;
    receipt.sender_id = msg.sender_id;
    receipt.receiver_id = msg.receiver_id;
    receipt.msg_status = msg.msg_status; //MsgStatus_Received;
    [self writeDataToSocket:receipt];
}

-(void)notifyDelegates:(AbstractPacket *)packet packetType:(PacketType)packetType{
    
    //外部禁止 ->操作数据库sqlite ->所有sqlite全部封装在 -IMClient里
    for (id delegate in self.delegates) {
        if (delegate && [delegate respondsToSelector:@selector(didReceivePacket:packetType:)]) {
            [delegate didReceivePacket:packet packetType:packetType];
        }
    }
}

//业务处理 - 操作 - sqlite数据库 -缓存
-(void)insert_msg_to_db:(ChatPacket *)msg{
    
    NSString *dui_fang_id; //对方ID
    
    if ([msg.sender_id isEqualToString:UserEntity.sharedUser.user_id]) { //自己发送的
        dui_fang_id = msg.receiver_id;
    }else{
        dui_fang_id = msg.sender_id;
    }
    
    ChatSession *last_msg = [DBTool latest_session:dui_fang_id];
    int interval = msg.create_timestamp - last_msg.create_timestamp;
    
    if (interval > 60 * 5 || last_msg == nil) { //超过 5 分钟 或者 是第一条消息 => 插入时间cell
        ChatPacket *time_msg = [[ChatPacket alloc]init];
        time_msg.msg_type = MsgType_Time;
        time_msg.sender_id = msg.sender_id;
        time_msg.receiver_id = msg.receiver_id;
        time_msg.create_timestamp = msg.create_timestamp;
        [DBTool insertMsg:time_msg]; //插入时间cell
    }
    
    ChatSession *session = [ChatSession mj_objectWithKeyValues:msg.mj_keyValues];
    [DBTool insertMsg:msg];
    [DBTool insertOrUpdateSession:session]; //更新 or 插入 session表 ,最新一条记录
}

-(void)addDelegate:(id<IMClientDelegate>)delegate{
    [self connectToServer];
    if ([self.delegates containsObject:delegate] == NO)//防止重复添加
        [self.delegates addObject:delegate];
}

-(void)removeDelegate:(id<IMClientDelegate>)delegate{
    [self.delegates removeObject:delegate];
}

//[socket writeData:]
-(void)writeDataToSocket:(AbstractPacket *)packet{
    
    if (self.connectionState == ConnectionState_Disconnect) {
        packet.msg_status = MsgStatus_Failed;
        [DBTool updateMsgStatus:packet];
        [self notifyDelegates:packet packetType:PacketType_Receipt]; //发送失败,更新本地 list
        return;
    }
    
    NSMutableData *mutableData=[NSMutableData data];
    [mutableData appendData:[Utils intToData:[packet getPacketType]]]; //packet type
    NSData *body = [Utils encodeToData:packet];
    [mutableData appendData:[Utils intToData:body.length]]; //body length
    [mutableData appendData:body]; //body
    
    [self.socket writeData:mutableData withTimeout:ConnectingTimeoutInterval tag:packet.msg_id];
    [self.socket readDataWithTimeout:-1 tag:-1]; // <=-1 一直监听TCP端口
}

-(NSMutableData *)bufferData{
    if (_bufferData == nil) {
        _bufferData = [NSMutableData data];
    }
    return _bufferData;
}
@end
