//
//  AddressListController.h
//  Folder
//
//  Created by chen on 2021/4/22.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface AddressListController : UIViewController

@property(copy, nonatomic) void (^selectBlock)(NSDictionary *addressDic);

@end

NS_ASSUME_NONNULL_END
