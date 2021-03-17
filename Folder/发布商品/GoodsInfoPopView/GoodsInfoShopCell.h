//
//  GoodsInfoShopCell.h
//  Folder
//
//  Created by chen on 2021/3/10.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GoodsInfoShopCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UIImageView *avatar_image;

@property (weak, nonatomic) IBOutlet UILabel *name_label;

@property (weak, nonatomic) IBOutlet UILabel *sub_label;

@property (weak, nonatomic) IBOutlet UIButton *focus_btn;
@end

NS_ASSUME_NONNULL_END
