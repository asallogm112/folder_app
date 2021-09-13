//
//  TextFieldArrayController.h
//  Folder
//
//  Created by chen on 2020/5/3.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface TextFieldArrayController : UIViewController

@property (nonatomic, strong) NSArray *title_array;
@property (nonatomic, strong) NSString *title_label_text;
@property (nonatomic, strong) void(^callbackBlock)(NSArray *title_Array);

@end

NS_ASSUME_NONNULL_END
