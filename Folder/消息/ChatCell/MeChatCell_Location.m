//
//  MeChatCell_Location.m
//  Folder
//
//  Created by chen on 2020/6/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "MeChatCell_Location.h"
#import <BaiduMapAPI_Map/BMKMapView.h>
#import <SDWebImage.h>
#import "UserEntity.h"

@interface MeChatCell_Location ()
@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UILabel *subtitle_label;
@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet BMKMapView *map_view;
   
@property (nonatomic, strong) ChatMsgPacket *chat_msg;
@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *indicator;

@property (weak, nonatomic) IBOutlet UILabel *msg_status_label;

@end

@implementation MeChatCell_Location

- (void)awakeFromNib {
    [super awakeFromNib];
     
    self.map_view.zoomLevel = 15;
    self.map_view.userInteractionEnabled = NO;
    
    NSDictionary *avatar_dic = UserEntity.sharedUser.avatar;
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]] placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
}

-(void)fill_view:(ChatMsgPacket *)msg{
    _chat_msg = msg;
    self.title_label.text = msg.text;
    self.subtitle_label.text = msg.sub_text;
    
    [self.map_view setCenterCoordinate:CLLocationCoordinate2DMake(msg.latitude, msg.longitude)];
    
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

@end
