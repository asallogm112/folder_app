//
//  AddSkuItemCell_Footer.m
//  Folder
//
//  Created by chen on 2022/5/1.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "AddSkuItemCell_Footer.h"

@implementation AddSkuItemCell_Footer

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.title_label.layer.cornerRadius = 6;
    self.title_label.layer.borderWidth = 1;
    self.title_label.layer.borderColor = [UIColor colorWithRed:225/255.0 green:225/255.0 blue:225/255.0 alpha:1].CGColor;
}

@end
