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
    
    self.delete_btn.layer.cornerRadius = self.delete_btn.frame.size.width / 2;
}

@end
