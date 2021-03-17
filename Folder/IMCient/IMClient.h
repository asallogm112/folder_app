//
//  IMClient.h
//  NettyTest
//
//  Created by chen on 2019/12/21.
//  Copyright © 2019 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "AbstractPacket.h"

#define HeartBeatTimeInterval 1 * 10 //2分钟
#define ConnectingTimeoutInterval 30 //timeout 秒

typedef NS_ENUM(NSUInteger, ConnectionState) {
    ConnectionState_Disconnect,
    ConnectionState_Connecting,
    ConnectionState_Connected,
};

#pragma mark - 外部禁止 -数据库sqlite操作 -所有sqlite全部封装在 -IMClient & DBTool里
@protocol IMClientDelegate <NSObject>

-(void)didReceivePacket:(AbstractPacket *_Nonnull )packet packetType:(PacketType)packetType;//接收到消息回调

@optional
-(void)timeoutWriteWithTag:(long)tag;//超时回调

@end


NS_ASSUME_NONNULL_BEGIN

@interface IMClient : NSObject

@property (nonatomic, assign) ConnectionState connectionState;
     
+(instancetype)sharedClient;

#pragma mark - methods

-(void)connectToServer;
-(void)sendMsg:(ChatMsgPacket *)msg_packet;

-(void)addDelegate:(id<IMClientDelegate>)delegate;
-(void)removeDelegate:(id<IMClientDelegate>)delegate;

-(void)notifyReceivePacket:(AbstractPacket *)packet packetType:(PacketType)packetType;

//please use sharedClient singleton method
+ (instancetype)new  NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
@end

NS_ASSUME_NONNULL_END
