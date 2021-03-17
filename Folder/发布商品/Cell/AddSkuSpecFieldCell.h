//
//  AddSkuSpecFieldCell.h
//  Folder
//
//  Created by chen on 2021/1/14.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AddSkuSpecFieldCell : UICollectionViewCell
@property (weak, nonatomic) IBOutlet UITextField *input_field;
@property (weak, nonatomic) IBOutlet UIButton *add_btn;

@property (weak, nonatomic) IBOutlet UIButton *clear_btn;

@end

NS_ASSUME_NONNULL_END
