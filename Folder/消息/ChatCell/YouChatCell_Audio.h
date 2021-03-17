//
//  YouChatCell_Audio.h
//  NettyTest
//
//  Created by chen on 2020/1/6.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "AbstractPacket.h"
#import <UIImageView+WebCache.h>

NS_ASSUME_NONNULL_BEGIN

@interface YouChatCell_Audio : UITableViewCell

@property(weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (nonatomic, strong) NSURL *absolute_url; 
@property (nonatomic, strong) ChatMsgPacket *msgPacket; //播放语音, 隐藏红点

-(void)fill_view:(ChatMsgPacket *)msg;
@end

NS_ASSUME_NONNULL_END
