//
//  ShopBannerCell.m
//  Folder
//
//  Created by chen on 2022/5/8.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "ShopBannerCell.h"
#import <SDWebImage.h>
#import "LocationRouteController.h"
#import "ChatViewController.h"
#import "ShopMomentsController.h"
#import "BulletinListController.h"
#import "CreateShopController.h"
#import "ImagePreview.h"
#import "BannersViewController.h"

@interface ShopBannerCell (){
    NSMutableDictionary *_shop_dic;
}

@property (weak, nonatomic) IBOutlet UIView *avatar_view;
@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet UILabel *name_label;
@property (weak, nonatomic) IBOutlet UILabel *desc_label;

@property (weak, nonatomic) IBOutlet UIButton *phone_btn;
@property (weak, nonatomic) IBOutlet UIButton *map_btn;
@property (weak, nonatomic) IBOutlet UILabel *address_label;
@property (weak, nonatomic) IBOutlet UIButton *follow_btn;
@property (weak, nonatomic) IBOutlet UIButton *msg_btn;

@property (weak, nonatomic) IBOutlet UILabel *moments_label;
@property (weak, nonatomic) IBOutlet UILabel *bulletin_label;

@property (weak, nonatomic) IBOutlet UIView *moments_view;
@property (weak, nonatomic) IBOutlet UIView *bulletin_view;

@end

@implementation ShopBannerCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.avatar_view.layer.cornerRadius = self.avatar_view.frame.size.width/2;
    self.avatar_image.layer.cornerRadius = self.avatar_image.frame.size.width/2;

    self.moments_view.layer.borderColor = [UIColor whiteColor].CGColor;
    self.bulletin_view.layer.borderColor = [UIColor groupTableViewBackgroundColor].CGColor;
}

-(void)fill_view:(NSMutableDictionary *)dic{
    
    _shop_dic = dic;
    
    NSDictionary *avatar_dic = _shop_dic[@"avatar_image"];
    [self.avatar_image sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]]];
    
    self.name_label.text = _shop_dic[@"name"];
    self.desc_label.text = _shop_dic[@"introduce"];
    self.address_label.text = [NSString stringWithFormat:@"地址: %@ %@",_shop_dic[@"area"],_shop_dic[@"address"]];
    
    if ([dic[@"me_following"] boolValue] == YES) {
        
        [self.follow_btn setTitle:@"已关注" forState:(UIControlStateNormal)];
        [self.follow_btn setBackgroundColor:[UIColor colorWithRed:150/255.0 green:150/255.0 blue:150/255.0 alpha:1]];
    }else{
        [self.follow_btn setTitle:@"+ 关注" forState:(UIControlStateNormal)];
        [self.follow_btn setBackgroundColor:[UIColor colorWithRed:232/255.0 green:68/255.0 blue:90/255.0 alpha:1]];
    }
}

- (IBAction)show_avatar:(UIButton *)sender {
    
    NSDictionary *dic = _shop_dic[@"avatar_image"];
    
    CGRect frame = [UIApplication.sharedApplication.keyWindow convertRect:sender.frame fromView:sender.superview];
    
    [ImagePreview showWithArray:@[dic] originalAnimationFrame:frame index:0];
}

- (IBAction)to_shop_info_vc:(id)sender {
    
    BannersViewController *vc = [[BannersViewController alloc]init];
    vc.shop_id = _shop_dic[@"shop_id"]; //todo
    vc.bannerArray = _shop_dic[@"banner_list"];
    UINavigationController *navi = (id) UIApplication.sharedApplication.keyWindow.rootViewController;
    
    UIViewController *top = navi.visibleViewController;

    [((UINavigationController *)top.parentViewController) pushViewController:vc animated:YES];
}

- (IBAction)show_map:(id)sender {
    
    UINavigationController *root = (id) UIApplication.sharedApplication.keyWindow.rootViewController;
    UIViewController *navi = root.visibleViewController;
    
    LocationRouteController *vc = [[LocationRouteController alloc]init];
    vc.latitude = [_shop_dic[@"latitude"] doubleValue];
    vc.longitude = [_shop_dic[@"longitude"] doubleValue];
    
    vc.name = _shop_dic[@"name"];
    vc.address = [NSString stringWithFormat:@"地址: %@ %@",_shop_dic[@"area"],_shop_dic[@"address"]];
    
    [navi.navigationController pushViewController:vc animated:YES];
}

- (IBAction)phone_call:(id)sender {
    
    NSString *phone = [NSString stringWithFormat:@"telprompt://%@",_shop_dic[@"phone"]];
    phone = [phone stringByReplacingOccurrencesOfString:@" " withString:@""];
    [UIApplication.sharedApplication openURL:[NSURL URLWithString:phone] options:@{} completionHandler:nil];
}

- (IBAction)follow_this:(id)sender {
    
    BOOL me_following = [_shop_dic[@"me_following"] boolValue];
    
    _shop_dic[@"me_following"] = @(!me_following);
    
    if ([_shop_dic[@"me_following"] boolValue] == YES) {
        
        [self.follow_btn setTitle:@"已关注" forState:(UIControlStateNormal)];
        [self.follow_btn setBackgroundColor:[UIColor colorWithRed:150/255.0 green:150/255.0 blue:150/255.0 alpha:1]];
    }else{
        [self.follow_btn setTitle:@"+ 关注" forState:(UIControlStateNormal)];
        [self.follow_btn setBackgroundColor:[UIColor colorWithRed:232/255.0 green:68/255.0 blue:90/255.0 alpha:1]];
    }
}

- (IBAction)send_msg:(id)sender {
    
    UINavigationController *root = (id) UIApplication.sharedApplication.keyWindow.rootViewController;
    UIViewController *navi = root.visibleViewController;
    
    ChatViewController *vc = [[ChatViewController alloc]init];
    
    vc.receiver_id = _shop_dic[@"user_id"];
    vc.receiver_name = _shop_dic[@"name"];
    NSDictionary *avatar_dic = _shop_dic[@"avatar_image"];
    vc.receiver_avatar = avatar_dic[@"image_url_small"];
    
    [navi.navigationController pushViewController:vc animated:YES];
}

- (IBAction)to_moments_vc:(id)sender {
    
    UINavigationController *root = (id) UIApplication.sharedApplication.keyWindow.rootViewController;
    UIViewController *navi = root.visibleViewController;
    
    ShopMomentsController *vc = [[ShopMomentsController alloc]init];
    vc.shop_id = _shop_dic[@"shop_id"];
    [navi.navigationController pushViewController:vc animated:YES];
}

- (IBAction)to_bulletin_vc:(id)sender {
    
    UINavigationController *root = (id) UIApplication.sharedApplication.keyWindow.rootViewController;
    UIViewController *navi = root.visibleViewController;
    
    BulletinListController *vc = [[BulletinListController alloc]init];
    vc.shop_id = _shop_dic[@"shop_id"];
    [navi.navigationController pushViewController:vc animated:YES];
}

//used for autosize
-(UICollectionViewLayoutAttributes *)preferredLayoutAttributesFittingAttributes:(UICollectionViewLayoutAttributes *)layoutAttributes{
    
    CGSize size = [self.contentView systemLayoutSizeFittingSize:layoutAttributes.size];
    
    CGRect cellFrame = layoutAttributes.frame;
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    cellFrame.size = CGSizeMake(width, size.height);
    
    layoutAttributes.frame = cellFrame;
    
    return layoutAttributes;
}

@end
