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
@property (nonatomic, strong) NSDictionary *model;
 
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

-(void)fill_view:(NSDictionary *)model{
    _model = model;
    
    self.name_label.text = _model[@"shop_name"];
    self.title_label.text = _model[@"title"];
    
    [self.avatar_btn sd_setImageWithURL:[NSURL URLWithString:model[@"avatar_large"]] forState:(UIControlStateNormal) placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
    
    if ([_model[@"comment_count"] intValue] > 0) {
        
        NSString *title = [NSString stringWithFormat:@"%@",_model[@"comment_count"]];
        self.comment_btn.titleLabel.text = title;
        [self.comment_btn setTitle:title forState:(UIControlStateNormal)];
        
    }else{
        self.comment_btn.titleLabel.text = @"评论";
        [self.comment_btn setTitle:@"评论" forState:(UIControlStateNormal)];
    }
    
    if ([_model[@"like_count"] intValue]> 0) {
        
        NSString *title = [NSString stringWithFormat:@"%@",_model[@"like_count"]];
        self.like_btn.titleLabel.text = title;
        [self.like_btn setTitle:title forState:(UIControlStateNormal)];
    }else{
        self.like_btn.titleLabel.text = @"赞";
        [self.like_btn setTitle:@"赞" forState:(UIControlStateNormal)];
    }
     
    int create_time = [_model[@"create_time"] intValue];
    int now = [[NSDate date] timeIntervalSince1970];
    
    int delta = now - create_time;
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
    
    NSArray *images = _model[@"image_list"];
    NSDictionary *model = images.firstObject;
    
    [self.image_view sd_setImageWithURL:[NSURL URLWithString:model[@"image_url_small"]]];
     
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
    
    NSArray *image_list = _model[@"image_list"];
    NSDictionary *model = image_list.firstObject;
    CGRect animateFrame = [UIApplication.sharedApplication.keyWindow convertRect:view.frame fromView:self];
    
    [VideoPlayerView showWithWeb:model animateFrame:animateFrame];
}

@end
