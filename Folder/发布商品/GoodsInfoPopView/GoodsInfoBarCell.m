//
//  GoodsInfoBarCell.m
//  Folder
//
//  Created by chen on 2021/3/12.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "GoodsInfoBarCell.h"

@implementation GoodsInfoBarCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

-(void)prepareForReuse{
    [super prepareForReuse];
    self.arrow_image.hidden = YES;
}

@end
