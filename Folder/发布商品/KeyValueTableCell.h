//
//  KeyValueTableCell.h
//  Folder
//
//  Created by chen on 2021/1/7.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface KeyValueTableCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *key_label;
@property (weak, nonatomic) IBOutlet UILabel *value_label;

@end

NS_ASSUME_NONNULL_END
