//
//  SessionSettingController.h
//  Folder
//
//  Created by chen on 2021/3/25.
//  Copyright © 2021 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface SessionSettingController : UIViewController

@property (nonatomic, strong) NSString *receiver_id; //对方id
@property (nonatomic, strong) NSString *receiver_name; //对方name
@property (nonatomic, strong) NSString *receiver_avatar; //对方avatar

@end

NS_ASSUME_NONNULL_END
