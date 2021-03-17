//
//  AddSkuGridCell_3.h
//  Folder
//
//  Created by chen on 2021/1/18.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AddSkuGridCell_3 : UITableViewCell

@property (weak, nonatomic) IBOutlet UILabel *label_1;

@property (weak, nonatomic) IBOutlet UITextField *input_1;
@property (weak, nonatomic) IBOutlet UITextField *input_2;

@property (weak, nonatomic) IBOutlet UIView *top_line_1;
@property (weak, nonatomic) IBOutlet UIView *btm_whole_line;

@property (nonatomic, strong) NSMutableDictionary *sku_item_price_dic; //used in cell for row

@end

NS_ASSUME_NONNULL_END
