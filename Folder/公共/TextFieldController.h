//
//  TextFieldController.h
//  Folder
//
//  Created by chen on 2021/1/8.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface TextFieldController : UIViewController

@property (nonatomic, copy) void (^callbackBlock)(NSString *input_text);

@property (nonatomic, strong) NSString *inputted_text; //从上个页面 带过去

@property (nonatomic, strong) NSString *title_label_text; //替换 : 编辑资料

@property (nonatomic, assign) UIKeyboardType keyboardType;  //设置 键盘的 type : UIKeyboardTypeDefault

@end

NS_ASSUME_NONNULL_END
