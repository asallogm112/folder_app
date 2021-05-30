//
//  SessionListCell_Item.m
//  NettyTest
//
//  Created by chen on 2020/1/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "SessionListCell_Item.h" 
#import <UIImageView+WebCache.h>
#import "UserEntity.h"

@implementation SessionListCell_Item

-(void)awakeFromNib{
    [super awakeFromNib];
    
    UIButton *button = [UIButton buttonWithType:(UIButtonTypeCustom)];
    [button setTitle:@"11" forState:(UIControlStateNormal)];
    button.backgroundColor = [UIColor redColor];
    
    UIButton *button2 = [UIButton buttonWithType:(UIButtonTypeCustom)];
    [button2 setTitle:@"222" forState:(UIControlStateNormal)];
    button2.backgroundColor = [UIColor greenColor];
    
//    [self setRightUtilityButtons:@[button,button2]];
    
    UIView *bg_view = [[UIView alloc]initWithFrame:self.bounds];
    bg_view.backgroundColor = [UIColor colorNamed:@"bg_session_item"];
    
    self.selectedBackgroundView = bg_view;
}

-(void)fill_view:(ChatSession *)session{
      
    NSString *avatar_url;
    if ([session.sender_id isEqualToString:UserEntity.sharedUser.user_id]) { //myself
        self.nameLabel.text = session.receiver_name;
        avatar_url = session.receiver_avatar;
    }else{
        self.nameLabel.text = session.sender_name;
        avatar_url = session.sender_avatar;
    }
    if (session.unread_count > 0) {
        self.badge_label.hidden = NO;
        self.badge_label.text = [NSString stringWithFormat:@"%d",session.unread_count];
    }else{
        self.badge_label.hidden = YES;
    }
    
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_url] placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
    [self setTime:session.create_time];
    
    switch (session.msg_type) {
        case MsgType_Text:
            self.lastMsgLabel.text = session.text;
            break;
        case MsgType_Image:
            self.lastMsgLabel.text = @"[图片]";
            break;
        case MsgType_Audio:
            self.lastMsgLabel.text = @"[语音]";
            break;
        case MsgType_Video:
            self.lastMsgLabel.text= @"[视频]";
            break;
        case MsgType_Location:
            self.lastMsgLabel.text = @"[位置]";
            break;
        default:
            break;
    }
}

-(void)setTime:(int)time{
     
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:time];
    NSCalendar *calendar = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian];
    [calendar setFirstWeekday:2];
    
    NSCalendarUnit unit = NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay | NSCalendarUnitHour | NSCalendarUnitMinute | NSCalendarUnitWeekday;
    NSDateComponents *cellTime = [calendar components:unit fromDate:date];
    NSDateComponents *nowTime = [calendar components:unit fromDate:[NSDate date]];
    
    if (cellTime.day == nowTime.day) {
        self.timeLabel.text=[NSString stringWithFormat:@"%02zd:%02zd",cellTime.hour,cellTime.minute];
    }else if ((nowTime.day - cellTime.day) == 1){
        self.timeLabel.text = @"昨天";
    }else if ((nowTime.day - cellTime.day) == 2){
        self.timeLabel.text = @"两天前";
    }else if ((nowTime.day - cellTime.day) == 3){
        self.timeLabel.text = @"三天前";
    }else{
        self.timeLabel.text = [NSString stringWithFormat:@"%zi/%zi/%zi",cellTime.year,cellTime.month,cellTime.day];
    }
}

@end
