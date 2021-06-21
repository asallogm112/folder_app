//
//  YouChatCell_Location.m
//  Folder
//
//  Created by chen on 2020/6/4.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "YouChatCell_Location.h"
#import <BaiduMapAPI_Map/BMKMapView.h>
#import <SDWebImage.h>


@interface YouChatCell_Location ()

@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UILabel *subtitle_label;
@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet BMKMapView *map_view;
 
@property (nonatomic, strong) ChatMsgPacket *chat_msg;
 
@end

@implementation YouChatCell_Location

- (void)awakeFromNib {
    [super awakeFromNib]; 
     
    self.map_view.zoomLevel = 16;
    self.map_view.userInteractionEnabled = NO;
}

-(void)fill_view:(ChatMsgPacket *)msg{
    _chat_msg = msg;
    self.title_label.text = msg.text;
    self.subtitle_label.text = msg.sub_text;
    
    [self.map_view setCenterCoordinate:CLLocationCoordinate2DMake(msg.latitude, msg.longitude)];
    
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:msg.sender_avatar] placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
}

@end
