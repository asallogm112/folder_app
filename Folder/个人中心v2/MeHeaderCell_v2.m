//
//  MeHeaderCell_v2.m
//  Folder
//
//  Created by chen on 2022/7/2.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "MeHeaderCell_v2.h"
#import "SDWebImage.h"
#import "ImagePreview.h"


@interface MeHeaderCell_v2 ()
@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet UILabel *nickname_label;
@property (weak, nonatomic) IBOutlet UIImageView *gender_image;
@property (weak, nonatomic) IBOutlet UILabel *signature_label;

@property (nonatomic, strong) NSDictionary *dic;
@end

@implementation MeHeaderCell_v2

- (void)awakeFromNib {
    [super awakeFromNib];
    
}

-(void)fill_view:(NSDictionary *)dic{
    
    _dic = dic;
    
    NSDictionary *avatar_dic = _dic[@"avatar_image"];

    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]]];
    
    self.nickname_label.text = _dic[@"nickname"] ? : _dic[@"name"];
    
    if ([_dic[@"gender"] intValue] == 0) {

        self.gender_image.image = [UIImage imageNamed:@"gender_male_18"];
        
    }else if ([_dic[@"gender"] intValue] == 1) {

        self.gender_image.image = [UIImage imageNamed:@"gender_female_18"];
    }
    
    self.signature_label.text = [NSString stringWithFormat:@"%@",_dic[@"signature"] ? : _dic[@"introduce"]];
}

-(IBAction)show_avatar:(UIButton *)sender{
    NSDictionary *dic = _dic[@"avatar_image"];
    
    CGRect frame = [UIApplication.sharedApplication.keyWindow convertRect:sender.frame fromView:sender.superview];
    
    [ImagePreview showWithArray:@[dic] originalAnimationFrame:frame index:0];
}
@end
