//
//  CartSectionHeaderView.m
//  Folder
//
//  Created by chen on 2021/4/28.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "CartSectionHeaderView.h"
#import <SDWebImage.h>


@interface CartSectionHeaderView ()

@property (weak, nonatomic) IBOutlet UIImageView *cover_image;
@property (weak, nonatomic) IBOutlet UILabel *name_label;

@property (weak, nonatomic) IBOutlet UILabel *status_label; //default: hidden
@end

@implementation CartSectionHeaderView

-(void)fill_view:(NSDictionary *)dic{
    
    NSDictionary *shop_dic = dic[@"shop"];
    NSDictionary *avatar_dic = shop_dic[@"avatar_image"];
    
    [self.cover_image sd_setImageWithURL:[NSURL URLWithString:avatar_dic[@"image_url_small"]]];
    self.name_label.text = shop_dic[@"shop_name"];
    
    if (dic[@"order_status"] || dic[@"status_code"]) {
        self.status_label.hidden = NO;
        self.status_label.text = dic[@"order_status"];
    }
}

@end
