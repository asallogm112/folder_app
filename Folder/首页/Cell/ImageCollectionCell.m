//
//  ImageCollectionCell.m
//  Nearby
//
//  Created by chen on 2020/3/20.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ImageCollectionCell.h"

@implementation ImageCollectionCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.delete_btn.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.75];
}

@end
