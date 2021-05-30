//
//  GoodsInfoShopCell.m
//  Folder
//
//  Created by chen on 2021/3/10.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "GoodsInfoShopCell.h"

@implementation GoodsInfoShopCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.avatar_image.layer.cornerRadius = self.avatar_image.frame.size.width / 2;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

@end
