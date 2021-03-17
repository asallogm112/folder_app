//
//  MeChatCell_Text.m
//  NettyTest
//
//  Created by chen on 2020/1/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "MeChatCell_Text.h"


@implementation MeChatCell_Text
 
-(void)fill_view:(ChatMsgPacket *)msg{
    
    self.msgLabel.text = msg.text;
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:msg.sender_avatar] placeholderImage:[UIImage imageNamed:@"avatar_icon"]];
    
    self.failedBtn.hidden = YES;
    self.indicator.hidden = YES;
    [self.indicator stopAnimating];
    
    if (msg.msg_status == MsgStatus_Sending) {
        self.indicator.hidden = NO;
        [self.indicator startAnimating];
    }else if (msg.msg_status == MsgStatus_Failed) {
        self.failedBtn.hidden = NO; 
    }
    
}

+(CGFloat)calculateHeight:(ChatMsgPacket *)msg{
    CGFloat height = 12 + 10;
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    CGSize maxSize = CGSizeMake(width -70 - 12 - 14 - 12 - 44 - 12, MAXFLOAT);

    CGSize size = [msg.text boundingRectWithSize:maxSize options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:17]} context:nil].size;
     
    height += ceilf(size.height);
    height += 10 + 12;
    
    if (height < 68) {
        return 68;
    }
    return height;
}

@end
