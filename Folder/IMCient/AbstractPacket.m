//
//  AbstractPack.m
//  NettyTest
//
//  Created by chen on 2019/12/29.
//  Copyright © 2019 CJ. All rights reserved.
//

#import "AbstractPacket.h"
#import "Utils.h"
#import "UserEntity.h"

@implementation AbstractPacket

- (int)getPacketType{
    return PacketType_Chat;
}
 
-(instancetype)init{
    self=[super init];
    if (self) {
        int timestamp = [[NSDate date] timeIntervalSince1970];
        self.create_timestamp = timestamp;
        self.token = [Utils createToken];
    }
    return self;
}

@end


@implementation LoginPacket

- (int)getPacketType{
    return PacketType_Login;
}

@end


@implementation ChatPacket

-(instancetype)init{
    self = [super init];
    if (self) {
        uint32_t random = arc4random_uniform(1000 * 10000); //1千万
        int timestamp = [[NSDate date] timeIntervalSince1970];
        self.msg_id = timestamp + random; //随机数 + 时间戳
        self.sender_id = UserEntity.sharedUser.user_id;
        self.sender_name = UserEntity.sharedUser.nickname;
        self.sender_avatar = UserEntity.sharedUser.avatar[@"image_url_small"];
    }
    return self;
}

- (int)getPacketType{
    return PacketType_Chat;
}
  
@end


@implementation ReceiptPacket

- (int)getPacketType{
    return PacketType_Receipt;
}

@end

@implementation HeartBeatPacket

- (int)getPacketType{
    return PacketType_HeartBeat;
}

@end

@implementation ChatSession

@end
