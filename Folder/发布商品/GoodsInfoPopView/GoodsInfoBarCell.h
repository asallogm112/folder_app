//
//  GoodsInfoBarCell.h
//  Folder
//
//  Created by chen on 2021/3/12.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GoodsInfoBarCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *text_label;
@property (weak, nonatomic) IBOutlet UIImageView *arrow_image;

@end

NS_ASSUME_NONNULL_END
