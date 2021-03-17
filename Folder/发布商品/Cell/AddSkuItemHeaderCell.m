//
//  AddSkuItemHeaderCell.m
//  Folder
//
//  Created by chen on 2021/1/13.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "AddSkuItemHeaderCell.h"

@implementation AddSkuItemHeaderCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

-(void)prepareForReuse{
    [super prepareForReuse];
    self.input_field.text = @"";
}
@end
