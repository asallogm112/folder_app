//
//  AddSkuItemCell_Image.h
//  Folder
//
//  Created by chen on 2022/4/30.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AddSkuItemCell_Image : UITableViewCell<UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UITextField *input_field;
@property (weak, nonatomic) IBOutlet UIButton *delete_btn;
@property (weak, nonatomic) IBOutlet UIButton *image_btn;

@property (nonatomic, strong) NSMutableDictionary *dic;
@end

NS_ASSUME_NONNULL_END
