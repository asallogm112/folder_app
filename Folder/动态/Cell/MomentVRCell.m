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
@end

@implementation MomentVRCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.web_view.scrollView.scrollEnabled = NO;
    self.web_view.scrollView.showsHorizontalScrollIndicator = NO;
    self.web_view.scrollView.showsHorizontalScrollIndicator = NO;
    
}
 

-(void)fill_view:(NSDictionary *)model{
     
    self.name_label.text = model[@"name"];
    [self.avatar_btn sd_setImageWithURL:[NSURL URLWithString:model[@"avatar_large"]] forState:(UIControlStateNormal) placeholderImage:[UIImage imageNamed:@"avatar_square_90"]];
    
    self.title_label.text = [NSString stringWithFormat:@"%@",model[@"title"]];
    
    [self.web_view loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:@"http://127.0.0.1:5501/index.html"]]];
}

@end
