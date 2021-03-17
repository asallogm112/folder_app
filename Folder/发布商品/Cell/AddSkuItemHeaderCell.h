//
//  AddSkuItemHeaderCell.h
//  Folder
//
//  Created by chen on 2021/1/13.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AddSkuItemHeaderCell : UICollectionReusableView

@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UITextField *input_field;

@end

NS_ASSUME_NONNULL_END
