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

@property (nonatomic, copy) void (^callback)(NSString *text);

@property (nonatomic, strong) NSString *inputted_text;

@property (nonatomic, strong) NSString *label_title;

@property (nonatomic, assign) UIKeyboardType keyboardType;  

@end

NS_ASSUME_NONNULL_END
