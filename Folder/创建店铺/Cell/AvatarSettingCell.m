//
//  AvatarSettingCell.m
//  Folder
//
//  Created by chen on 2021/1/7.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "AvatarSettingCell.h"

@implementation AvatarSettingCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    self.avatar_image.layer.cornerRadius = self.avatar_image.frame.size.width / 2;
}
 


@end
