//
//  YouChatCell_Text.m
//  NettyTest
//
//  Created by chen on 2020/1/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "YouChatCell_Text.h"
#import <UIImageView+WebCache.h>

@interface YouChatCell_Text ()
@property (weak, nonatomic) IBOutlet UILabel *msgLabel;
@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@end

@implementation YouChatCell_Text
 
-(void)fill_view:(ChatPacket *)pkt{
    
    ChatPacket_Text *msg = (ChatPacket_Text *)pkt;
    
    self.msgLabel.text = msg.text;
    
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:msg.receiver_avatar] placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
}

@end
