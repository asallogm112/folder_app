//
//  ShopGoodsCell_Row.m
//  Folder
//
//  Created by chen on 2022/5/9.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "ShopGoodsCell_Row.h"

@implementation ShopGoodsCell_Row

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

-(UICollectionViewLayoutAttributes *)preferredLayoutAttributesFittingAttributes:(UICollectionViewLayoutAttributes *)layoutAttributes{
    
    CGSize size = [self.contentView systemLayoutSizeFittingSize:layoutAttributes.size];
    
    CGRect cellFrame = layoutAttributes.frame;
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    cellFrame.size = CGSizeMake(width, size.height);
    
    layoutAttributes.frame = cellFrame;
    
    return layoutAttributes;
}
@end
