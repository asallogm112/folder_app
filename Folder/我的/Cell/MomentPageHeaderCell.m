//
//  MomentPageHeaderCell.m
//  Folder
//
//  Created by chen on 2021/5/14.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "MomentPageHeaderCell.h"
#import <SDWebImage.h>
#import "ImagePreview.h"
#import "HttpClient.h"
#import "Utils.h"
#import "ChatViewController.h"


@interface MomentPageHeaderCell ()

@property (weak, nonatomic) IBOutlet UIView *border_view;

@property (weak, nonatomic) IBOutlet UIImageView *header_bg_image;
@property (weak, nonatomic) IBOutlet UIButton *avatar_image;
@property (weak, nonatomic) IBOutlet UILabel *fans_label;
@property (weak, nonatomic) IBOutlet UILabel *following_label;

@property (weak, nonatomic) IBOutlet UIButton *follow_btn;
@property (weak, nonatomic) IBOutlet UIButton *msg_btn;

@property(nonatomic, strong) NSDictionary *data_dic;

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
    
    _data_dic = dic;
    
    [self.header_bg_image sd_setImageWithURL:[NSURL URLWithString:@"https://z1.muscache.cn/pictures/carson/carson-1580700791270/original/1e054f70-2ed1-49b8-a109-e56ec5c52041.jpg"]];
    
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:dic[@"avatar_url_small"]] forState:(UIControlStateNormal)];
    
    [self fill_follow_btn:dic];
    
}

- (IBAction)show_avatar:(UIButton *)sender {
    
    NSMutableDictionary *dic = @{}.mutableCopy;
    [dic setValue:_data_dic[@"avatar_url_small"] forKey:@"image_url_small"];
    [dic setValue:_data_dic[@"avatar_url_large"] forKey:@"image_url_large"];
    
    UIView *view = UIApplication.sharedApplication.keyWindow;
    
    CGRect animateFrame = [view convertRect:sender.frame fromView:self.superview];
    
    [ImagePreview showImageDicArray:@[dic] animateFrame:animateFrame index:0];
}

- (IBAction)do_follow:(UIButton *)sender {
    
    sender.enabled = NO;
    [HttpClient POST:@"user/follow_user" parameters:@{@"follow_id":self.data_dic[@""]} success:^(id  _Nonnull json) {
        
        sender.enabled = YES;
        
        NSDictionary *dic = json[@"data"];
        [self fill_follow_btn:dic];
        
    } failure:^(NSError * _Nonnull error) {
        sender.enabled = YES;
    }];
}

-(void)fill_follow_btn:(NSDictionary *)dic{
    
    BOOL is_following = [dic[@"is_following"] boolValue];
    
    if (is_following) {
        NSString *title = @"已关注";
        self.follow_btn.titleLabel.text = title;
        [self.follow_btn setTitle:title forState:(UIControlStateNormal)];
        [self.follow_btn setBackgroundColor:[Utils hexColor:@"#999999"]];
    }else{
        NSString *title = @"+ 关注";
        self.follow_btn.titleLabel.text = title;
        [self.follow_btn setTitle:title forState:(UIControlStateNormal)];
        [self.follow_btn setBackgroundColor:[Utils hexColor:@"#E9455A"]];
    }
}

- (IBAction)do_chat:(id)sender {
    
    UINavigationController *navi = (id)UIApplication.sharedApplication.keyWindow.rootViewController;
    
    UIViewController *visibleVC = navi.visibleViewController;;
    UINavigationController *current_navi = (id)visibleVC.parentViewController;
    
    ChatViewController *vc = [[ChatViewController alloc]init];
    
    vc.receiver_id = self.data_dic[@"user_id"];
    vc.receiver_name = self.data_dic[@"nickname"];
    vc.receiver_avatar = self.data_dic[@"avatar_url_small"];

    if ([current_navi isKindOfClass:[UINavigationController class]]) {
        [current_navi pushViewController:vc animated:YES];
    }
}

@end
