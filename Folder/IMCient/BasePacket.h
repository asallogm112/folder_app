//
//  AbstractPack.h
//  NettyTest
//
//  Created by chen on 2019/12/29.
//  Copyright © 2019 CJ. All rights reserved.
//

#import <Foundation/Foundation.h> 

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(int, PacketType) {
    PacketType_HeartBeat,   //0
    PacketType_Login,       //1
    PacketType_Receipt,     //2
    PacketType_Chat,        //3
    PacketType_Group,       //4
    PacketType_Live,        //5
    PacketType_Forward,     //6
    PacketType_Logout,
};

typedef NS_ENUM(int, MsgType) {
    MsgType_Text ,
    MsgType_Image ,
    MsgType_Audio ,
    MsgType_Video ,
    MsgType_Location ,
    MsgType_Goods ,
    MsgType_VideoCall ,
    MsgType_VoiceCall ,
    MsgType_RedEnvelope ,
    MsgType_Recall,
    MsgType_AudioRecording ,
    MsgType_Time ,
};

typedef NS_ENUM(int, MsgStatus) {
    MsgStatus_Sending  = 0, //发送中..
    MsgStatus_Sent     = 1, //已发送
    MsgStatus_Failed   = 2, //失败
    MsgStatus_Received = 3, //已接收,未读
    MsgStatus_Read     = 4, //已读
};

typedef NS_ENUM(int, ActionType) {
    ActionType_Join,
    ActionType_Leave,
};

//BasePacket
@interface BasePacket : NSObject
 
@property (nonatomic, assign) int id; //for fmdb, primary id
@property (nonatomic, assign) int msg_id;
@property (nonatomic, assign) int msg_type;
@property (nonatomic, assign) int msg_status;
@property (nonatomic, assign) int packet_type;
@property (nonatomic, assign) int create_timestamp;
@property (nonatomic, strong) NSString *token;

@end

//HeartBeatPacket
@interface HeartBeatPacket : BasePacket

@end

//LoginPacket
@interface LoginPacket : BasePacket

@property (nonatomic, strong) NSString *user_id;

@end

//ReceiptPacket
@interface ReceiptPacket : BasePacket

@property (nonatomic, strong) NSString *sender_id;
@property (nonatomic, strong) NSString *receiver_id;

@end

//GroupPacket
@interface GroupPacket : BasePacket

@property (nonatomic, assign) ActionType actionType;
@property (nonatomic, strong) NSString *group_id;
@end

//ChatPacket
@interface ChatPacket : BasePacket

@property (nonatomic, strong) NSString *sender_id;
@property (nonatomic, strong) NSString *sender_name;
@property (nonatomic, strong) NSString *sender_avatar;

@property (nonatomic, strong) NSString *receiver_id;
@property (nonatomic, strong) NSString *receiver_name;
@property (nonatomic, strong) NSString *receiver_avatar;

@end

//ChatPacket_Text
@interface ChatPacket_Text : ChatPacket

@property (nonatomic, strong) NSString *text; //MsgType_Text

@end

//ChatPacket_Image
@interface ChatPacket_Image : ChatPacket

@property (nonatomic, assign) NSUInteger image_width; //MsgType_Image && MsgType_Video
@property (nonatomic, assign) NSUInteger image_height; //MsgType_Image && MsgType_Video

@property (nonatomic, strong) NSString *image_url; //网络图片URL MsgType_Image && MsgType_Video
@property (nonatomic, strong) NSString *image_local_url; //本地URL && 相对地址 , 发送聊天的时候 remove

@end

//ChatPacket_Audio
@interface ChatPacket_Audio : ChatPacket
@property (nonatomic, assign) int duration; //MsgType_Video && MsgType_Audio
@property (nonatomic, strong) NSString *audio_url; //MsgType_Audio
@property (nonatomic, strong) NSString *audio_local_url; //本地URL && 相对地址 ,remove

@end

//ChatPacket_Video
@interface ChatPacket_Video : ChatPacket_Image

@property (nonatomic, assign) int duration; //MsgType_Video && MsgType_Audio
@property (nonatomic, strong) NSString *video_url; //MsgType_Video
@property (nonatomic, strong) NSString *video_local_url; //本地URL && 相对地址 ,remove

@end

//ChatPacket_Location
@interface ChatPacket_Location : ChatPacket

@property (nonatomic, assign) double latitude; //MsgType_Location
@property (nonatomic, assign) double longitude; //MsgType_Location

@property (nonatomic, strong) NSString *name;
@property (nonatomic, strong) NSString *address;
@end

//ChatPacket_Goods
@interface ChatPacket_Goods : ChatPacket

@property (nonatomic, strong) NSString *goods_id;

@end

//ChatPacket_VideoCall
@interface ChatPacket_VideoCall : ChatPacket

@end

//ChatPacket_VoiceCall
@interface ChatPacket_VoiceCall : ChatPacket

@end

NS_ASSUME_NONNULL_END
