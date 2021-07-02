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
    
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:dic[@"avatar_url_small"]]];
    
    self.nickname_label.text = dic[@"nickname"];
    self.sub_label.text = dic[@"signature"];
    
    if ([dic[@"gender"] intValue] == 0) {
        self.icon_image.image = [UIImage imageNamed:@"gender_male"];
    }else if ([dic[@"gender"] intValue] == 1) {
        self.icon_image.image = [UIImage imageNamed:@"gender_female"];
    }else if ([dic[@"gender"] intValue] == 1) {
        self.icon_image.image = [UIImage imageNamed:@"gender_female"];
    }
    
    if ([dic[@"following_status"] intValue] == 0) {
        
        [self.follow_btn setBackgroundColor:[UIColor redColor]];
        [self.follow_btn setTitle:@"关注" forState:(UIControlStateNormal)];
        
    }else if ([dic[@"following_status"] intValue] == 1) {
        
        [self.follow_btn setBackgroundColor:[UIColor colorWithRed:200/255.0 green:200/255.0 blue:200/255.0 alpha:1]];
        [self.follow_btn setTitle:@"已关注" forState:(UIControlStateNormal)];
        
    }else{
        [self.follow_btn setBackgroundColor:[UIColor colorWithRed:200/255.0 green:200/255.0 blue:200/255.0 alpha:1]];
        [self.follow_btn setTitle:@"互相关注" forState:(UIControlStateNormal)];
    }
}

@end
