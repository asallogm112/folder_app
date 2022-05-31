//
//  ShopInfoInputCell.h
//  Folder
//
//  Created by chen on 2022/4/24.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ShopInfoInputCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UITextField *input_field;
@property (weak, nonatomic) IBOutlet UILabel *required_label;

@end

NS_ASSUME_NONNULL_END
