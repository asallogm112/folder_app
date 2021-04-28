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

@end

@implementation CartSectionHeaderView

-(void)fill_view:(NSDictionary *)dic{
    
    [self.cover_image sd_setImageWithURL:[NSURL URLWithString:dic[@"avatar_url"]]];
    self.name_label.text = dic[@"shop_name"];
}

@end
