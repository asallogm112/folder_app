//
//  ImageLabelCell.m
//  Folder
//
//  Created by chen on 2022/7/13.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "ImageLabelCell.h"

@implementation ImageLabelCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    UIView *bg_view = [[UIView alloc]init];
    CGFloat rgb = 62/255.0;
    bg_view.backgroundColor = [UIColor colorWithRed:rgb green:rgb blue:rgb alpha:1];
    self.selectedBackgroundView = bg_view;
}

@end
