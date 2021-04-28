//
//  MeHeaderCell.m
//  Folder
//
//  Created by chen on 2021/4/15.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "MeHeaderCell.h"
#import <SDWebImage.h>

@interface MeHeaderCell ()

@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet UILabel *nickname_label;
@property (weak, nonatomic) IBOutlet UIImageView *gender_image;
@property (weak, nonatomic) IBOutlet UIButton *edit_btn;
@property (weak, nonatomic) IBOutlet UILabel *signature_label;

@property (weak, nonatomic) IBOutlet UILabel *moments_count_label;
@property (weak, nonatomic) IBOutlet UILabel *following_count_label;
@property (weak, nonatomic) IBOutlet UILabel *followers_count_label;

@end

@implementation MeHeaderCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
}

-(void)fill_view:(NSDictionary *)dic{
    
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:dic[@"avatar_small"]]];
    
    self.nickname_label.text = [NSString stringWithFormat:@"%@",dic[@"nickname"]];
    
    if ([dic[@"gender"] intValue] == 0) {

        self.gender_image.image = [UIImage imageNamed:@"gender_male_18"];
        
    }else if ([dic[@"gender"] intValue] == 1) {

        self.gender_image.image = [UIImage imageNamed:@"gender_female_18"];
    }
    
    self.signature_label.text = [NSString stringWithFormat:@"%@",dic[@"signature"]];
    self.signature_label.text = @"简介: 这是什么地方的健康路径开了家附近SDK联合国灵魂收割是多少苟富贵";
    
    self.moments_count_label.text = [NSString stringWithFormat:@"%@",dic[@"moments_count"]];
    self.following_count_label.text = [NSString stringWithFormat:@"%@",dic[@"following_count"]];
    self.followers_count_label.text = [NSString stringWithFormat:@"%@",dic[@"followers_count"]];
}

@end
