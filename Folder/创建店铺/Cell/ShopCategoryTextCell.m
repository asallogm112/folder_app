//
//  ShopCategoryTextCell.m
//  Folder
//
//  Created by chen on 2020/4/14.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ShopCategoryTextCell.h"
 

@implementation ShopCategoryTextCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.layer.borderColor = [UIColor whiteColor].CGColor;
    self.layer.borderWidth = 1;
    self.layer.cornerRadius = 6;
}
 
 
@end
