//
//  YouChatCell_Text.m
//  NettyTest
//
//  Created by chen on 2020/1/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "YouChatCell_Text.h"
#import <UIImageView+WebCache.h>
#import "UserEntity.h"

@interface YouChatCell_Text ()
@property (weak, nonatomic) IBOutlet UILabel *msgLabel;
@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@end

@implementation YouChatCell_Text
 
-(void)fill_view:(ChatMsgPacket *)msg{
    
    self.msgLabel.text = msg.text;
    NSString *avatar_url;
    if ([msg.sender_id isEqualToString:UserEntity.sharedUser.user_id]) { //myself
        avatar_url = msg.receiver_avatar;
    }else{
        avatar_url = msg.sender_avatar;
    }
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_url] placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
}

@end
