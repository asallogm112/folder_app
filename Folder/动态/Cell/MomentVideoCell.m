//
//  MomentVideoCell.m
//  Nearby
//
//  Created by chen on 2020/3/24.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "MomentVideoCell.h"
#import <SDWebImage.h>
#import "VideoPlayerView.h"

@interface MomentVideoCell ()
@property (nonatomic, strong) NSDictionary *dic;
 
@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UILabel *time_label;
 
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *widthConst;
@property (weak, nonatomic) IBOutlet NSLayoutConstraint *heightConst;

@property (weak, nonatomic) IBOutlet UIImageView *image_view;

@end

@implementation MomentVideoCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(preview_video:)];
    [self.image_view addGestureRecognizer:tap];
}

-(void)fill_view:(NSDictionary *)dic{
    _dic = dic;
    
    NSDictionary *user_dic = dic[@"shop"];
    
    if (user_dic == nil) {
        user_dic = dic[@"user"];
    }
    NSDictionary *avatar_dic = user_dic[@"avatar_image"];
    
    [self.avatar_btn sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]] forState:(UIControlStateNormal) placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
    
    self.name_label.text = user_dic[@"shop_name"] ? : user_dic[@"nickname"];
    
    self.title_label.text = _dic[@"moment_title"];
    
    if ([_dic[@"comments_count"] intValue] > 0) {
        
        NSString *title = [NSString stringWithFormat:@"%@",_dic[@"comments_count"]];
        self.comment_btn.titleLabel.text = title;
        [self.comment_btn setTitle:title forState:(UIControlStateNormal)];
        
    }else{
        self.comment_btn.titleLabel.text = @"评论";
        [self.comment_btn setTitle:@"评论" forState:(UIControlStateNormal)];
    }
    
    if ([_dic[@"like_count"] intValue]> 0) {
        
        NSString *title = [NSString stringWithFormat:@"%@",_dic[@"like_count"]];
        self.like_btn.titleLabel.text = title;
        [self.like_btn setTitle:title forState:(UIControlStateNormal)];
    }else{
        self.like_btn.titleLabel.text = @"赞";
        [self.like_btn setTitle:@"赞" forState:(UIControlStateNormal)];
    }
     
    int create_timestamp = [_dic[@"create_timestamp"] intValue];
    int now = [[NSDate date] timeIntervalSince1970];
    
    int delta = now - create_timestamp;
    if (delta < 60 * 60 * 24){ //1天之内
        self.time_label.text = @"今天";
    }else if (delta < 60 * 60 * 24 * 2){ //昨天
        self.time_label.text = @"昨天";
    }else{ //n天前
        delta = delta / 60 / 60 / 24;
        self.time_label.text = [NSString stringWithFormat:@"%d天前",delta];
    }
    [self calculate_size];
}

-(void)calculate_size{
    
    NSDictionary *video_dic = _dic[@"video"];
    
    [self.image_view sd_setImageWithURL:[NSURL URLWithString:video_dic[@"image_url_large"]]];
     
    CGFloat max_width = UIScreen.mainScreen.bounds.size.width - 70 - 40;
    
//    if else deprecated ->default ratio 4:3
    
//    float image_width = [model[@"image_width"] floatValue];
//    float image_height = [model[@"image_height"] floatValue];
//    float aspect_ratio = image_width / image_height;
     
//    if (aspect_ratio > 1) { //宽 > 高
//
//        CGFloat height = max_width / aspect_ratio;
//        if (height < 160) { //275 ÷ 2.5 = 160
//            height = 160;
//        }
//        self.widthConst.constant = max_width;
//        self.heightConst.constant = height;
//
//    }else{ //宽 < 高
//
//        CGFloat new_height = 240;
//        CGFloat new_width = new_height * aspect_ratio ;
//        if (new_width < 160) {
//            new_width = 160;
//        }
//        self.widthConst.constant = new_width;
//        self.heightConst.constant = new_height;
//    }
    
    self.widthConst.constant = max_width;
    self.heightConst.constant = max_width * 3 / 4;
}

-(void)preview_video:(UIGestureRecognizer *)gesture{
    UIView *view = gesture.view;
    
    NSDictionary *video_dic = _dic[@"video"];
    
    CGRect originalAnimationFrame = [UIApplication.sharedApplication.keyWindow convertRect:view.frame fromView:self];
    
    [VideoPlayerView showWithWeb:video_dic originalAnimationFrame:originalAnimationFrame];
}

@end
