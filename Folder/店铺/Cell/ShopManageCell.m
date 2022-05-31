//
//  ShopManageCell.m
//  Folder
//
//  Created by chen on 2022/4/15.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "ShopManageCell.h"

@implementation ShopManageCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    
    self.shadow_view.layer.shadowOffset = CGSizeMake(0, 1);

    self.shadow_view.layer.shadowColor = [UIColor lightGrayColor].CGColor;

    self.shadow_view.layer.shadowOpacity = 0.75;

    self.shadow_view.layer.shadowRadius = 3;

    self.shadow_view.layer.masksToBounds = NO;
}

@end
