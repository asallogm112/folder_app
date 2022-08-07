//
//  AbstractPack.m
//  NettyTest
//
//  Created by chen on 2019/12/29.
//  Copyright © 2019 CJ. All rights reserved.
//

#import "BasePacket.h"
#import "Utils.h"
#import "UserEntity.h"

@implementation BasePacket

-(instancetype)init{
    self=[super init];
    if (self) {
        uint32_t random = arc4random_uniform(1000 * 10000); //1千万
        int timestamp = [[NSDate date] timeIntervalSince1970];
        self.msg_id = timestamp + random; //随机数 + 时间戳
        self.create_timestamp = timestamp;
        self.token = [Utils createToken];
    }
    return self;
}

@end


@implementation LoginPacket

-(int)packet_type{
    return PacketType_Login;
}

-(NSData *)encode{
    NSMutableData *data = [NSMutableData data];
    
    char body[1024] = {0};
    
    int i = 0;
    body[i++] = PacketType_Login;
    
    body[i++] = 0;
    body[i++] = 0;
    
    body[i++] = 'L';
    body[i++] = 'O';
    body[i++] = 'G';
    
    body[i++] = self.user_id.length;
    memcpy(&body[i], self.user_id.UTF8String, self.user_id.length);
    i += self.user_id.length;
    
    body[1] = (i - 3) >> 8;
    body[2] = (i - 3) >> 0;
    [data appendBytes:body length:i];
    
    return data;
}
@end

//ReceiptPacket
@implementation ReceiptPacket

- (int)packet_type{
    return PacketType_Receipt;
}

@end

//HeartBeatPacket
@implementation HeartBeatPacket

-(int)packet_type{
    return PacketType_HeartBeat;
}

-(NSData *)encode{
    
    NSMutableData *data = [NSMutableData data];
    
    int i = 0;
    char body[10] = {0};
    body[i++] = PacketType_HeartBeat;
    
    body[i++] = 0x00;
    body[i++] = 0x00;
    
    [data appendBytes:body length:i];
    
    return data;
}
@end

@implementation GroupPacket

-(int)packet_type{
    return PacketType_Group;
}

@end

//ChatPacket
@implementation ChatPacket

-(instancetype)init{
    self = [super init];
    if (self) {
        self.msg_status = MsgStatus_Sending;
        self.packet_type = PacketType_Chat;
        self.sender_id = UserEntity.sharedUser.user_id;
        self.sender_name = UserEntity.sharedUser.nickname;
        self.sender_avatar = UserEntity.sharedUser.avatar[@"image_url_small"];
    }
    return self;
}
@end

//ChatPacket_Text
@implementation ChatPacket_Text

- (instancetype)init
{
    self = [super init];
    if (self) {
        self.msg_type = MsgType_Text;
    }
    return self;
}

@end

@implementation ChatPacket_Image

- (instancetype)init
{
    self = [super init];
    if (self) {
        self.msg_type = MsgType_Image;
    }
    return self;
}

@end

@implementation ChatPacket_Audio

- (instancetype)init
{
    self = [super init];
    if (self) {
        self.msg_type = MsgType_Audio;
    }
    return self;
}

@end

@implementation ChatPacket_Video

@end

@implementation ChatPacket_Location

- (instancetype)init
{
    self = [super init];
    if (self) {
        self.msg_type = MsgType_Location;
    }
    return self;
}

@end

@implementation ChatPacket_Goods

@end

