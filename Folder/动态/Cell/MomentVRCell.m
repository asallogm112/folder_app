//
//  MomentVRCell.m
//  Folder
//
//  Created by chen on 2020/8/24.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "MomentVRCell.h"
#import "WebViewCache.h"
#import <SDWebImage.h>

@interface MomentVRCell ()<WKNavigationDelegate>
@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UILabel *time_label;
@property (nonatomic, strong) NSString *vr_url; //for cell reuse
@property(nonatomic, strong) NSDictionary *dic;
@end

@implementation MomentVRCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.web_view.scrollView.scrollEnabled = NO;
    self.web_view.scrollView.showsHorizontalScrollIndicator = NO;
    self.web_view.scrollView.showsHorizontalScrollIndicator = NO;
    
}
 

-(void)fill_view:(NSDictionary *)dic{
    _dic = dic;
    
    self.title_label.text = _dic[@"moment_title"];
    
    NSDictionary *user_dic = dic[@"shop"];
    
    if (user_dic == nil) {
        user_dic = dic[@"user"];
    }
    NSDictionary *avatar_dic = user_dic[@"avatar_image"];
    
    [self.avatar_btn sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]] forState:(UIControlStateNormal) placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
    
    self.name_label.text = user_dic[@"shop_name"] ? : user_dic[@"nickname"];
    
    
    [self.web_view loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:@"http://127.0.0.1:5501/index.html"]]];
}

@end
