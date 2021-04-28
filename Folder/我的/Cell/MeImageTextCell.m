//
//  MeImageTextCell.m
//  Folder
//
//  Created by chen on 2021/4/15.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "MeImageTextCell.h"

@implementation MeImageTextCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    [self reset];
}

-(void)prepareForReuse{
    [super prepareForReuse];
    
    [self reset];
}

-(void)reset{

    self.icon_1.image = nil;
    self.label_1.text = @"";
    
    self.icon_2.image = nil;
    self.label_2.text = @"";
    
    self.icon_3.image = nil;
    self.label_3.text = @"";
    
    self.icon_4.image = nil;
    self.label_4.text = @"";
}

@end
