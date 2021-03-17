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

@interface MeChatCell_Location ()
@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UILabel *subtitle_label;
@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet BMKMapView *map_view;
   
@property (nonatomic, strong) ChatMsgPacket *chat_msg;
@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *indicator;
@property (weak, nonatomic) IBOutlet UIButton *failed_btn;

@end

@implementation MeChatCell_Location

- (void)awakeFromNib {
    [super awakeFromNib];
     
    self.map_view.zoomLevel = 15;
    self.map_view.userInteractionEnabled = NO;
}

-(void)fill_view:(ChatMsgPacket *)msg{
    _chat_msg = msg;
    self.title_label.text = msg.text;
    self.subtitle_label.text = msg.extra;
    
    [self.map_view setCenterCoordinate:CLLocationCoordinate2DMake(msg.latitude, msg.longitude)];
    
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:msg.sender_avatar] placeholderImage:[UIImage imageNamed:@"avatar_icon"]];
    
    self.failed_btn.hidden = YES;
    self.indicator.hidden = YES;
    if (msg.msg_status == MsgStatus_Failed) {
        self.failed_btn.hidden = NO;
    }else if (msg.msg_status == MsgStatus_Sending){
        self.indicator.hidden = NO;
    }
}

@end
