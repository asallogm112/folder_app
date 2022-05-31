//
//  MeHeaderCell.m
//  Folder
//
//  Created by chen on 2021/4/15.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "MeHeaderCell.h"
#import <SDWebImage.h>
#import "ImagePreview.h"

@interface MeHeaderCell (){
    NSDictionary *_user_dic;
}

@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet UILabel *nickname_label;
@property (weak, nonatomic) IBOutlet UIImageView *gender_image;
@property (weak, nonatomic) IBOutlet UIButton *edit_btn;
@property (weak, nonatomic) IBOutlet UILabel *signature_label;

@property (weak, nonatomic) IBOutlet UILabel *moments_count_label;
@property (weak, nonatomic) IBOutlet UILabel *following_count_label;
@property (weak, nonatomic) IBOutlet UILabel *fans_count_label;

@end

@implementation MeHeaderCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    //icon: http://ci.xiaohongshu.com/icons/user/gender-female-v1.png
    //bg: http://sns-avatar-qc.xhscdn.com/user_banner/default/h210-b50.png?imageView2/2/w/540/format/jpg
}

-(void)layoutSubviews{
    [super layoutSubviews];
    self.avatar_image.layer.cornerRadius = self.avatar_image.frame.size.width / 2;
}

-(void)fill_view:(NSDictionary *)user_dic{
    
    _user_dic = user_dic;
    
    //http://thirdwx.qlogo.cn/mmopen/vi_32/Q0j4TwGTfTLK0IuVIic9bFCO4TibhWyibUURrAm9w2m32yicotjq2R2Yfpq9bdicbGKKWiakUZ306p5TvQOjFr13UHvQ/132
    NSDictionary *avatar_dic = user_dic[@"avatar_image"];

    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]]];
    
    self.nickname_label.text = user_dic[@"nickname"] ? : user_dic[@"name"];
    
    if ([user_dic[@"gender"] intValue] == 0) {

        self.gender_image.image = [UIImage imageNamed:@"gender_male_18"];
        
    }else if ([user_dic[@"gender"] intValue] == 1) {

        self.gender_image.image = [UIImage imageNamed:@"gender_female_18"];
    }
    
    self.signature_label.text = [NSString stringWithFormat:@"%@",user_dic[@"signature"] ? : user_dic[@"introduce"]];
    
    self.moments_count_label.text = [NSString stringWithFormat:@"%@",user_dic[@"moments_count"]];
    self.following_count_label.text = [NSString stringWithFormat:@"%@",user_dic[@"following_count"]];
    self.fans_count_label.text = [NSString stringWithFormat:@"%@",user_dic[@"fans_count"]];
}

-(IBAction)show_avatar:(UIButton *)sender{
    NSDictionary *dic = _user_dic[@"avatar_image"];
    
    CGRect frame = [UIApplication.sharedApplication.keyWindow convertRect:sender.frame fromView:sender.superview];
    
    [ImagePreview showWithArray:@[dic] originalAnimationFrame:frame index:0];
}
@end
