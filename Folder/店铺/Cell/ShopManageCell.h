//
//  ShopManageCell.h
//  Folder
//
//  Created by chen on 2022/4/15.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ShopManageCell : UICollectionViewCell

@property (weak, nonatomic) IBOutlet UIImageView *icon_image;
@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UILabel *subtitle_label;

@property (weak, nonatomic) IBOutlet UIView *shadow_view;

@end

NS_ASSUME_NONNULL_END
