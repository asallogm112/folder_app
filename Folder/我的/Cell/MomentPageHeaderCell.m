//
//  MomentPageHeaderCell.m
//  Folder
//
//  Created by chen on 2021/5/14.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "MomentPageHeaderCell.h"
#import <SDWebImage.h>


@interface MomentPageHeaderCell ()

@property (weak, nonatomic) IBOutlet UIView *border_view;

@property (weak, nonatomic) IBOutlet UIImageView *header_bg_image;
@property (weak, nonatomic) IBOutlet UIButton *avatar_image;
@property (weak, nonatomic) IBOutlet UILabel *fans_label;
@property (weak, nonatomic) IBOutlet UILabel *following_label;

@property (weak, nonatomic) IBOutlet UIButton *follow_btn;
@property (weak, nonatomic) IBOutlet UIButton *msg_btn;

@end

@implementation MomentPageHeaderCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

-(void)layoutSubviews{
    [super layoutSubviews];
    self.avatar_image.layer.cornerRadius = self.avatar_image.frame.size.width / 2;
    self.border_view.layer.cornerRadius = self.border_view.frame.size.height / 2;

}

-(void)fill_view:(NSDictionary *)dic{
    
    [self.header_bg_image sd_setImageWithURL:[NSURL URLWithString:@"https://z1.muscache.cn/pictures/carson/carson-1580700791270/original/1e054f70-2ed1-49b8-a109-e56ec5c52041.jpg"]];
    
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:dic[@"avatar_url"]] forState:(UIControlStateNormal)];
}

@end
