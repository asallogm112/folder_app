//
//  KeySwitchTableCell.m
//  Folder
//
//  Created by chen on 2021/3/29.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "KeySwitchTableCell.h"

@implementation KeySwitchTableCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.switch_btn.transform = CGAffineTransformMakeScale(0.85, 0.85);
}

@end
