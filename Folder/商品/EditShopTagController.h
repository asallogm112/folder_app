//
//  EditShopTagController.h
//  Folder
//
//  Created by chen on 2021/1/8.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface EditShopTagController : UIViewController

@property (nonatomic, strong) NSArray *tag_list;
@property (nonatomic, strong) NSString *title_label_text;

@property (nonatomic, copy) void (^callbackBlock)(NSArray *tag_list);

@end

NS_ASSUME_NONNULL_END
