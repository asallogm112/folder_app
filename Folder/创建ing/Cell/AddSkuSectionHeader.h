//
//  AddSkuSectionHeader.h
//  Folder
//
//  Created by chen on 2022/4/30.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AddSkuSectionHeader : UITableViewHeaderFooterView

@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UIButton *delete_btn;
@property (weak, nonatomic) IBOutlet UIButton *sort_btn;

@end

NS_ASSUME_NONNULL_END
