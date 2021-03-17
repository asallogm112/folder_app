//
//  MeChatCell_Image.m
//  Nearby
//
//  Created by chen on 2020/3/14.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "MeChatCell_Image.h"
#import "ImagePreview.h"

@interface MeChatCell_Image ()

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *width_constraint;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *height_constraint;
@property (nonatomic, strong) ChatMsgPacket *chat_msg;

@end

@implementation MeChatCell_Image

-(void)awakeFromNib{
    [super awakeFromNib];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(did_tap)];
    [self.image_view addGestureRecognizer:tap];
}

-(void)did_tap{
    NSDictionary *image_dic;
    if (self.chat_msg.image_url) {
        image_dic = @{@"image_small":self.chat_msg.image_local_url,@"image_large":self.chat_msg.image_local_url};
    }else{
        image_dic = @{@"image_small":[NSString stringWithFormat:@"%@/small",self.chat_msg.image_url],
                      @"image_large":[NSString stringWithFormat:@"%@/large",self.chat_msg.image_url]};
    }
     
    CGRect animateFrame = [UIApplication.sharedApplication.keyWindow convertRect:self.image_view.frame fromView:self];
    [ImagePreview show_with_array:@[image_dic] animateFrame:animateFrame];
}

-(void)fill_view:(ChatMsgPacket *)msg{
    
    _chat_msg = msg;
    
    float image_width = msg.image_width;
    float image_height = msg.image_height;
    float ratio =  image_width/image_height;
     
    CGFloat max_value = 140;
    
    if (ratio > 1) { //宽 > 高
        self.width_constraint.constant = max_value;
        self.height_constraint.constant = max_value/ratio;
    }else{ //宽 < 高
        self.height_constraint.constant = max_value;
        self.width_constraint.constant = max_value * ratio;
    }
    
    self.indicator.hidden = YES;
    [self.indicator stopAnimating];
    self.failedBtn.hidden = YES;
    
    if (msg.msg_status == MsgStatus_Sending) {
        self.indicator.hidden = NO;
        [self.indicator startAnimating];
    }else if (msg.msg_status == MsgStatus_Failed){
        self.failedBtn.hidden = NO;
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
