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
    
    self.contentView.layer.borderColor = [UIColor colorNamed:@"line_234_222"].CGColor;
}

@end
