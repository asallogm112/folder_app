//
//  KeySwitchTableCell.h
//  Folder
//
//  Created by chen on 2021/3/29.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface KeySwitchTableCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *key_label;

@property (weak, nonatomic) IBOutlet UISwitch *switch_btn;

@end

NS_ASSUME_NONNULL_END
