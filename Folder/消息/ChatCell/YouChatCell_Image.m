//
//  YouChatCell_Image.m
//  Folder
//
//  Created by chen on 2020/5/29.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "YouChatCell_Image.h"
#import "UserEntity.h"
#import <SDWebImage.h>
#import "ImagePreview.h"

@interface YouChatCell_Image ()

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *width_constraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *height_constraint;

@property (weak, nonatomic) IBOutlet UIImageView *image_view;

@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (nonatomic, strong) ChatMsgPacket *chat_msg;

@end

@implementation YouChatCell_Image

-(void)awakeFromNib{
    [super awakeFromNib];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(did_tap_image)];
    [self.image_view addGestureRecognizer:tap];
}

-(void)did_tap_image{
    if (self.chat_msg.image_url) {
        NSDictionary *image_dic = @{@"image_url_small":self.chat_msg.image_url,
                                    @"image_url_large":self.chat_msg.image_url};
      
        CGRect originalAnimationFrame = [UIApplication.sharedApplication.keyWindow convertRect:self.image_view.frame fromView:self];
        [ImagePreview showImageDicArray:@[image_dic] originalAnimationFrame:originalAnimationFrame index:0];
    }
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
    
    [self.image_view sd_setImageWithURL:[NSURL URLWithString:[NSString stringWithFormat:@"%@/large",msg.image_url]]];
    
    float image_width = msg.image_width;
    float image_height = msg.image_height;
    if (image_height == 0) {
        image_height = 1; //todo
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
