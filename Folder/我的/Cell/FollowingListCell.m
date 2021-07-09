//
//  FollowingListCell.m
//  Folder
//
//  Created by chen on 2021/4/21.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "FollowingListCell.h"
#import <SDWebImage.h>

@interface FollowingListCell ()

@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet UILabel *nickname_label;
@property (weak, nonatomic) IBOutlet UIImageView *icon_image;
@property (weak, nonatomic) IBOutlet UILabel *sub_label;

@end

@implementation FollowingListCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

-(void)fill_view:(NSDictionary *)dic{
    
    NSDictionary *user_dic = dic[@"shop"];
    
    if (user_dic == nil) {
        user_dic = dic[@"user"];
    }
    NSDictionary *avatar_dic = user_dic[@"avatar_image"];
    
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]]];
    
    self.nickname_label.text = user_dic[@"nickname"] ? : user_dic[@"shop_name"];
    self.sub_label.text = user_dic[@"signature"] ? : user_dic[@"shop_profile"];
    
    if (dic[@"shop"]) {
        self.icon_image.image = [UIImage imageNamed:@"gender_male"]; //shop
    }
    else if ([user_dic[@"gender"] intValue] == 0) {
        self.icon_image.image = [UIImage imageNamed:@"gender_male"];
    }
    else if ([user_dic[@"gender"] intValue] == 1) {
        self.icon_image.image = [UIImage imageNamed:@"gender_female"];
    }
    
    if ([dic[@"following_status"] intValue] == 0) {
        
        [self.follow_btn setBackgroundColor:[UIColor redColor]];
        [self.follow_btn setTitle:@"关注" forState:(UIControlStateNormal)];
    }
    else if ([dic[@"following_status"] intValue] == 1) {
        
        [self.follow_btn setBackgroundColor:[UIColor colorWithRed:200/255.0 green:200/255.0 blue:200/255.0 alpha:1]];
        [self.follow_btn setTitle:@"已关注" forState:(UIControlStateNormal)];
    }else{
        [self.follow_btn setBackgroundColor:[UIColor colorWithRed:200/255.0 green:200/255.0 blue:200/255.0 alpha:1]];
        [self.follow_btn setTitle:@"互相关注" forState:(UIControlStateNormal)];
    }
}

@end
