//
//  DetailPromotionCell.h
//  Folder
//
//  Created by chen on 2020/4/24.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DetailPromotionCell : UITableViewCell
@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UILabel *content_label;

@property (weak, nonatomic) IBOutlet UIButton *right_btn;

@end

NS_ASSUME_NONNULL_END
