//
//  KeyValueTableCell.m
//  Folder
//
//  Created by chen on 2021/1/7.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "KeyValueTableCell.h"

@implementation KeyValueTableCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)prepareForReuse{
    [super prepareForReuse];
    self.value_label.text = @"";
    self.value_label.textAlignment = NSTextAlignmentRight;
    self.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
}

@end
