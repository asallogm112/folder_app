//
//  AvatarSettingCell.h
//  Folder
//
//  Created by chen on 2021/1/7.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AvatarSettingCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *title_label;

@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;
@property (weak, nonatomic) IBOutlet UILabel *required_label;

@end

NS_ASSUME_NONNULL_END
