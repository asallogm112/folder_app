//
//  ChatSession.h
//  Folder
//
//  Created by chen on 2022/6/22.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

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
