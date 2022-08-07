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
#import "OkHttp.h"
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
@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UILabel *signature_label;

@property(nonatomic, strong) NSDictionary *user_dic;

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

-(void)fill_view:(NSDictionary *)user_dic{
    
    _user_dic = user_dic;
//    [self.header_bg_image sd_setImageWithURL:[NSURL URLWithString:@"https://z1.muscache.cn/pictures/carson/carson-1580700791270/original/1e054f70-2ed1-49b8-a109-e56ec5c52041.jpg"]];
    self.header_bg_image.image = [UIImage imageNamed:@"default_header_bg"];
    
    NSDictionary *avatar_dic = _user_dic[@"avatar_image"];
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]] forState:(UIControlStateNormal)];
    
    self.name_label.text = user_dic[@"nickname"];
    self.signature_label.text = user_dic[@"signature"];
    
    [self fill_follow_btn:_user_dic];
    
}

- (IBAction)show_avatar:(UIButton *)sender {
    
    NSDictionary *avatar_dic = _user_dic[@"avatar_image"];
    if (avatar_dic == nil) {
        return;
    }
    
    UIView *view = UIApplication.sharedApplication.keyWindow;
    
    CGRect originalAnimationFrame = [view convertRect:sender.frame fromView:self.superview];
    
    [ImagePreview showWithArray:@[avatar_dic] originalAnimationFrame:originalAnimationFrame index:0];
}

- (IBAction)do_follow:(UIButton *)sender {
    
    sender.enabled = NO;
    [OkHttp POST:@"user/follow_user" parameters:@{@"follow_id":self.user_dic[@"user_id"]} success:^(id  _Nonnull json) {
        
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
    
    vc.receiver_id = self.user_dic[@"user_id"];
    vc.receiver_name = self.user_dic[@"nickname"];
    vc.receiver_avatar = self.user_dic[@"avatar_url_small"];

    if ([current_navi isKindOfClass:[UINavigationController class]]) {
        [current_navi pushViewController:vc animated:YES];
    }
}

@end
