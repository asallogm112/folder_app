//
//  ShopCategoryItemCell.h
//  Folder
//
//  Created by chen on 2020/4/21.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface ShopCategoryItemCell : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UILabel *sub_label;

-(void)show_selected;
-(void)show_normal;

-(void)show_rightTop_corner;
-(void)show_rightBtm_corner;
@end

NS_ASSUME_NONNULL_END
