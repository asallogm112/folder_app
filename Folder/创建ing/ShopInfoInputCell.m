//
//  ShopInfoInputCell.m
//  Folder
//
//  Created by chen on 2022/4/24.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "ShopInfoInputCell.h"

@interface ShopInfoInputCell ()<UITextFieldDelegate>
@property (weak, nonatomic) IBOutlet UIView *bg_view;

@end

@implementation ShopInfoInputCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.bg_view.layer.borderColor = [UIColor colorWithRed:200/255.0 green:200/255.0 blue:200/255.0 alpha:1].CGColor;
}

@end
