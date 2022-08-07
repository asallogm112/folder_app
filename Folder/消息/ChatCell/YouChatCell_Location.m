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
#import "LocationRouteController.h"

@interface YouChatCell_Location ()

@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UILabel *subtitle_label;
@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet BMKMapView *map_view;

@property (nonatomic, strong) ChatPacket_Location *msg;
 
@end

@implementation YouChatCell_Location

- (void)awakeFromNib {
    [super awakeFromNib]; 
     
    self.map_view.zoomLevel = 16;
    self.map_view.userInteractionEnabled = NO;
}

-(void)fill_view:(ChatPacket *)pkt{
    ChatPacket_Location *msg = (ChatPacket_Location *)pkt;
    
    _msg = msg;
    
    self.title_label.text = msg.name;
    self.subtitle_label.text = msg.address;
    
    [self.map_view setCenterCoordinate:CLLocationCoordinate2DMake(msg.latitude, msg.longitude)];
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:msg.sender_avatar] placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
}

-(IBAction)location_clicked:(UIButton *)sender{
    
    UINavigationController *navi = (id)UIApplication.sharedApplication.keyWindow.rootViewController;
    
    LocationRouteController *vc = [[LocationRouteController alloc]init];
    vc.latitude = _msg.latitude;
    vc.longitude = _msg.longitude;
    vc.name = _msg.name;
    vc.address = _msg.address;
    [navi pushViewController:vc animated:YES];
}
@end
