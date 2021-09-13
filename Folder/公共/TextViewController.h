//
//  TextViewController.h
//  Folder
//
//  Created by chen on 2021/1/9.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface TextViewController : UIViewController

@property (nonatomic, strong) NSString *inputted_text;

@property (nonatomic, strong) NSString *title_label_text;

@property (nonatomic, copy) void (^callbackBlock)(NSString *input_text);

@end

NS_ASSUME_NONNULL_END
