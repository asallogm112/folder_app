//
//  MeChatCell_Image.m
//  Nearby
//
//  Created by chen on 2020/3/14.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "MeChatCell_Image.h"
#import "ImagePreview.h"
#import <SDWebImage.h>
#import "UserEntity.h"

@interface MeChatCell_Image ()

@property (nonatomic, strong) ChatPacket_Image *chat_msg;
@property (weak, nonatomic) IBOutlet UILabel *msg_status_label;

@property (weak, nonatomic) IBOutlet UIImageView *image_view;
@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;

@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *indicator;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *width_constraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *height_constraint;
@end

@implementation MeChatCell_Image

-(void)awakeFromNib{
    [super awakeFromNib];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(did_tap_image)];
    [self.image_view addGestureRecognizer:tap];
    
    NSDictionary *avatar_dic = UserEntity.sharedUser.avatar;
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]] placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
}

-(void)did_tap_image{
    
    NSMutableDictionary *image_dic = @{}.mutableCopy;
    
    if (self.chat_msg.image_local_url) {
        [image_dic setValue:self.chat_msg.image_local_url forKey:@"image_url_small"];
        [image_dic setValue:self.chat_msg.image_local_url forKey:@"image_url_large"];
    }else{
        [image_dic setValue:self.chat_msg.image_url forKey:@"image_url_small"];
        [image_dic setValue:self.chat_msg.image_url forKey:@"image_url_large"];
    }
     
    CGRect originalAnimationFrame = [UIApplication.sharedApplication.keyWindow convertRect:self.image_view.frame fromView:self];
    [ImagePreview showWithArray:@[image_dic] originalAnimationFrame:originalAnimationFrame index:0];
}

-(void)fill_view:(ChatPacket *)pkt{
    
    ChatPacket_Image *msg = (ChatPacket_Image *)pkt;
    _chat_msg = msg;
    
    if (self.chat_msg.image_local_url) {
        [self.image_view sd_setImageWithURL:[NSURL URLWithString:msg.image_local_url] completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
            
            if (image) {
                NSLog(@"=== --  image_local_url: %@ --- : ",@"image");
            }else{
                [self.image_view sd_setImageWithURL:[NSURL URLWithString:msg.image_url]];
            }
        }];
    }else{
        [self.image_view sd_setImageWithURL:[NSURL URLWithString:msg.image_url]];
    }
    
    float image_width = msg.image_width;
    float image_height = msg.image_height;
    float ratio = image_width/image_height;
     
    CGFloat max_value = 140;
    
    if (ratio > 1) { //宽 > 高
        self.width_constraint.constant = max_value;
        self.height_constraint.constant = max_value/ratio;
    }else{ //宽 < 高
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

+(CGFloat)calculate_height:(ChatPacket *)pkt{
    
    CGFloat height = 44;

    ChatPacket_Image *msg = (ChatPacket_Image *)pkt;
    
    float image_width = msg.image_width;
    float image_height = msg.image_height;
    float ratio =  image_width/image_height;

    CGFloat max_value = 140;

    if (ratio > 1) { //宽 > 高
        height = max_value/ratio;
    }else{ //宽 < 高
        height = max_value;
    }
    return height;
}

@end
