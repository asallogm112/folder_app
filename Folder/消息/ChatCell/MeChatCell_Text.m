//
//  MeChatCell_Text.m
//  NettyTest
//
//  Created by chen on 2020/1/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "MeChatCell_Text.h"
#import "UserEntity.h"

@interface MeChatCell_Text ()

@property (weak, nonatomic) IBOutlet UILabel *msgLabel;
@property (weak, nonatomic) IBOutlet UILabel *msg_status_label;
@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *indicator;
@end

@implementation MeChatCell_Text

-(void)awakeFromNib{
    [super awakeFromNib];
    
    NSDictionary *avatar_dic = UserEntity.sharedUser.avatar;
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]] placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
}
 
-(void)fill_view:(ChatPacket *)pkt{
    
    ChatPacket_Text *msg = (ChatPacket_Text *)pkt;

    self.msgLabel.text = msg.text;
    
    self.failedBtn.hidden = YES;
    self.indicator.hidden = YES;
    [self.indicator stopAnimating];
    
    //update msg_status_label
    if (msg.msg_status == MsgStatus_Sending) {
        self.indicator.hidden = NO;
        [self.indicator startAnimating];
        self.msg_status_label.hidden = YES;
    }
    else if (msg.msg_status == MsgStatus_Failed) {
        self.failedBtn.hidden = NO;
        self.msg_status_label.hidden = YES;
    }
    else if (msg.msg_status == MsgStatus_Sent){
        self.msg_status_label.hidden = NO;
        self.msg_status_label.text = @"已发送";
        self.msg_status_label.textColor = [UIColor orangeColor];
    }
    else if (msg.msg_status == MsgStatus_Received){
        self.msg_status_label.hidden = NO;
        self.msg_status_label.text = @"已送达";
        self.msg_status_label.textColor = [UIColor systemGreenColor];
    }
    else if (msg.msg_status == MsgStatus_Read){
        self.msg_status_label.hidden = NO;
        self.msg_status_label.text = @"已读";
        self.msg_status_label.textColor = [UIColor grayColor];
    }
}

+(CGFloat)calculateHeight:(ChatPacket *)pkt{
    
    ChatPacket_Text *msg = (ChatPacket_Text *)pkt;
    
    CGFloat height = 5 + 10; //margin top, btm
    CGFloat screen_width = UIScreen.mainScreen.bounds.size.width;
    CGSize maxSize = CGSizeMake(screen_width - 12 - 42 - 12 - 12 - 12 - 70, MAXFLOAT);

    CGSize size = [msg.text boundingRectWithSize:maxSize options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingTruncatesLastVisibleLine attributes:@{NSFontAttributeName:[UIFont systemFontOfSize:17]} context:nil].size;
     
    height += ceilf(size.height);
    height += 10 + 10; //label, pad-top & pad-btm

    if (height < 44) {
        height = 44;
    }
    return height;
}

@end
