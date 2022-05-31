//
//  AbstractPack.h
//  NettyTest
//
//  Created by chen on 2019/12/29.
//  Copyright © 2019 CJ. All rights reserved.
//

#import <Foundation/Foundation.h> 

typedef NS_ENUM(NSUInteger, PacketType) {
    PacketType_HeartBeat = 0,
    PacketType_Login = 1,
    PacketType_Chat = 2,
    PacketType_Receipt = 3,
    PacketType_Recall = 4,
};

typedef NS_ENUM(NSUInteger, MsgStatus) {
    MsgStatus_Sending = 0, //发送中..
    MsgStatus_Sent = 1, //已发送
    MsgStatus_Failed = 2, //失败
    MsgStatus_Received = 3, //已接收,未读
    MsgStatus_Read = 4, //已读
};

typedef NS_ENUM(NSUInteger, MsgType) {
    MsgType_Text = 0,
    MsgType_Image = 1,
    MsgType_Audio = 2,
    MsgType_Video = 3,
    MsgType_Location = 4,
    MsgType_Product = 5,
    MsgType_Video_Call = 6,
    MsgType_Voice_Call = 7, //7
    MsgType_RedEnvelope , //8
    MsgType_MiniProgram , //9
    MsgType_AudioRecording , //10
    MsgType_Time , //11
};

@protocol AbstractPacket <NSObject>
-(int)getPacketType;
@end

NS_ASSUME_NONNULL_BEGIN
 
@interface AbstractPacket : NSObject <AbstractPacket>
 
@property (nonatomic, assign) int id; //for what fmdb ,primary id
@property (nonatomic, assign) int msg_id;
@property (nonatomic, assign) int msg_type;
@property (nonatomic, assign) int msg_status;
@property (nonatomic, assign) int create_timestamp;
@property (nonatomic, strong) NSString *token;

@end


@interface LoginPacket : AbstractPacket

@property (nonatomic, strong) NSString *phone;
@property (nonatomic, strong) NSString *user_id;
@property (nonatomic, strong) NSString *password;

@end


@interface ChatPacket : AbstractPacket
  
@property (nonatomic, strong) NSString *sender_id;
@property (nonatomic, strong) NSString *sender_name;
@property (nonatomic, strong) NSString *sender_avatar;

@property (nonatomic, strong) NSString *receiver_id;
@property (nonatomic, strong) NSString *receiver_name;
@property (nonatomic, strong) NSString *receiver_avatar;
//--- all above is required ----------------

@property (nonatomic, strong) NSString *text; //MsgType_Text
@property (nonatomic, strong) NSString *sub_text; //MsgType_Text

@property (nonatomic, assign) double latitude; //MsgType_Location
@property (nonatomic, assign) double longitude; //MsgType_Location
 
@property (nonatomic, assign) NSUInteger image_width; //MsgType_Image && MsgType_Video
@property (nonatomic, assign) NSUInteger image_height; //MsgType_Image && MsgType_Video
  
@property (nonatomic, strong) NSString *image_url; //网络图片URL MsgType_Image && MsgType_Video
 
@property (nonatomic, assign) int duration; //MsgType_Video && MsgType_Audio
@property (nonatomic, strong) NSString *audio_url; //MsgType_Audio
@property (nonatomic, strong) NSString *video_url; //MsgType_Video

@property (nonatomic, strong) NSString *image_local_url; //本地URL && 相对地址 , 发送聊天的时候 ignore
@property (nonatomic, strong) NSString *audio_local_url; //本地URL && 相对地址 ,ignore
@property (nonatomic, strong) NSString *video_local_url; //本地URL && 相对地址 ,ignore

@end

@interface ReceiptPacket : AbstractPacket

@property (nonatomic, strong) NSString *sender_id;
@property (nonatomic, strong) NSString *receiver_id;

@end

@interface HeartBeatPacket : AbstractPacket
  
@end

@interface ChatSession : NSObject
  
@property (nonatomic, assign) int msg_id;
@property (nonatomic, assign) int msg_type;
@property (nonatomic, assign) int msg_status;
@property (nonatomic, assign) int create_timestamp;

@property (nonatomic, strong) NSString *sender_id;
@property (nonatomic, strong) NSString *receiver_id;
  
@property (nonatomic, strong) NSString *sender_name;
@property (nonatomic, strong) NSString *receiver_name;

@property (nonatomic, strong) NSString *sender_avatar;
@property (nonatomic, strong) NSString *receiver_avatar;

@property (nonatomic, strong) NSString *text; //MsgType_Text, 其他(图片,视频,位置...)

@property (nonatomic, assign) int unread_count;
@property (nonatomic, assign) int sticky_on_top; //是否置顶
@property (nonatomic, assign) int sort_weight; // format: 2021 03 25 1411 (ymd hms)

@end
NS_ASSUME_NONNULL_END
