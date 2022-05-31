//
//  GoodsTableCell.h
//  Folder
//
//  Created by chen on 2022/5/10.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GoodsTableCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UIImageView *image_view;
@property (weak, nonatomic) IBOutlet UILabel *price_label;

@end

NS_ASSUME_NONNULL_END
