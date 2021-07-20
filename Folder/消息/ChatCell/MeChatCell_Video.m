//
//  MeChatCell_Video.m
//  Folder
//
//  Created by chen on 2021/7/12.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "MeChatCell_Video.h"
#import "VideoPlayerView.h"
#import <SDWebImage.h>
#import "UserEntity.h"

@interface MeChatCell_Video ()

@property (nonatomic, strong) ChatMsgPacket *chat_msg;
@property (weak, nonatomic) IBOutlet UILabel *msg_status_label;

@property (weak, nonatomic) IBOutlet UIImageView *image_view;
@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;

@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *indicator;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *width_constraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *height_constraint;

@end

@implementation MeChatCell_Video

-(void)awakeFromNib{
    [super awakeFromNib];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(did_tap_video)];
    [self.image_view addGestureRecognizer:tap];
    
    NSDictionary *avatar_dic = UserEntity.sharedUser.avatar;
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]] placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
}

-(void)did_tap_video{
    
    NSMutableDictionary *dic = @{}.mutableCopy;
    
    if (self.chat_msg.image_local_url) {
        [dic setValue:self.chat_msg.image_local_url forKey:@"image_url_small"];
        [dic setValue:self.chat_msg.image_local_url forKey:@"image_url_large"];
    }else{
        [dic setValue:self.chat_msg.image_url forKey:@"image_url_small"];
        [dic setValue:self.chat_msg.image_url forKey:@"image_url_large"];
    }
    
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
    
    [self.image_view sd_setImageWithURL:[NSURL URLWithString:msg.image_local_url]];
    
    float image_width = msg.image_width;
    float image_height = msg.image_height;
    float ratio =  image_width/image_height;
     
    CGFloat max_value = 140;
    
    if (ratio > 1) { //宽 > 高
        self.width_constraint.constant = max_value;
        self.height_constraint.constant = max_value/ratio;
    }
    else{ //宽 < 高
        self.height_constraint.constant = max_value;
        self.width_constraint.constant = max_value * ratio;
    }
    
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

+(CGFloat)calculate_height:(ChatMsgPacket *)msg{
    
    float image_width = msg.image_width;
    float image_height = msg.image_height;
    float ratio =  image_width/image_height;
     
    CGFloat max_value = 140;
    
    CGFloat height = 44;
    
    if (ratio > 1) { //宽 > 高
        height = max_value/ratio;
    }else{ //宽 < 高
        height = max_value;
    }
    return height;
}

@end
