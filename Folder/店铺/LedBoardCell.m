//
//  LedBoardCell.m
//  Folder
//
//  Created by chen on 2021/6/11.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "LedBoardCell.h"
#import <TXScrollLabelView.h>

@interface LedBoardCell ()

@property (strong, nonatomic) TXScrollLabelView *led_view;

@end

@implementation LedBoardCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.led_view = [TXScrollLabelView scrollWithTitle:@"1234567890--1234567890--1234567890--QWERTYUIO" type:(TXScrollLabelViewTypeLeftRight) velocity:1];
    
    [self addSubview:self.led_view];
    
    [self.led_view beginScrolling];
}

-(void)layoutSubviews{
    [super layoutSubviews];
    self.led_view.frame = CGRectMake(0, 0, 375, 70);
}


@end
