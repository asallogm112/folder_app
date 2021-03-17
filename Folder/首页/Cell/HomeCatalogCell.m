//
//  HomeCatalogCell.m
//  Nearby
//
//  Created by chen on 2020/3/20.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "HomeCatalogCell.h"

@implementation HomeCatalogCell

- (void)awakeFromNib {
    [super awakeFromNib];
    self.contentView.layer.borderWidth = 0.8f;
    CGFloat rgb = 234/255.0f;
    self.contentView.layer.borderColor = [UIColor colorWithRed:rgb green:rgb blue:rgb alpha:1].CGColor;
}

@end
