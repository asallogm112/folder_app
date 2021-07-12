//
//  YouChatCell_Video.m
//  Folder
//
//  Created by chen on 2021/7/12.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "YouChatCell_Video.h"
#import "UserEntity.h"
#import <SDWebImage.h>
#import "VideoPlayerView.h"

@interface YouChatCell_Video ()

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *width_constraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *height_constraint;

@property (weak, nonatomic) IBOutlet UIImageView *image_view;
@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (nonatomic, strong) ChatMsgPacket *chat_msg;

@end

@implementation YouChatCell_Video

-(void)awakeFromNib{
    [super awakeFromNib];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(did_tap_video)];
    [self.image_view addGestureRecognizer:tap];
}

-(void)did_tap_video{
    
    NSMutableDictionary *dic = @{}.mutableCopy;
    [dic setValue:self.chat_msg.image_url forKey:@"image_url_small"];
    [dic setValue:self.chat_msg.image_url forKey:@"image_url_large"];
    [dic setValue:@(self.chat_msg.image_width) forKey:@"image_width"];
    [dic setValue:@(self.chat_msg.image_height) forKey:@"image_height"];
    
    if (self.chat_msg.video_local_url) {
        [dic setValue:self.chat_msg.video_local_url forKey:@"video_url_fhd"];
    }
    else{
        [dic setValue:self.chat_msg.video_url forKey:@"video_url_fhd"];
    }
     
    CGRect originalAnimationFrame = [UIApplication.sharedApplication.keyWindow convertRect:self.image_view.frame fromView:self];
    [VideoPlayerView showWithWeb:dic originalAnimationFrame:originalAnimationFrame];
}

-(void)fill_view:(ChatMsgPacket *)msg{
    
    _chat_msg = msg;
    
    NSString *avatar_url;
    if ([msg.sender_id isEqualToString:UserEntity.sharedUser.user_id]) { //myself
        avatar_url = msg.receiver_avatar;
    }else{
        avatar_url = msg.sender_avatar;
    }
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_url] placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
    
    [self.image_view sd_setImageWithURL:[NSURL URLWithString:msg.image_url]];
    
    float image_width = msg.image_width;
    float image_height = msg.image_height;
    
    if (image_width == 0) {
        image_width = 140; //todo
    }
    if (image_height == 0) {
        image_height = 140; //todo
    }
    float ratio = image_width / image_height;
      
    CGFloat max_value = 140;
    
    if (ratio > 1) { //宽 > 高
        self.width_constraint.constant = max_value;
        self.height_constraint.constant = max_value/ratio;
    }else{ //宽 < 高
        self.height_constraint.constant = max_value;
        self.width_constraint.constant = max_value * ratio;
    }
}

@end
