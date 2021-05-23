//
//  ChatViewController.h
//  NettyTest
//
//  Created by chen on 2019/12/31.
//  Copyright © 2019 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

//before dark mode : bg_color: 236 237 238
@interface ChatViewController : UIViewController
 
//must && required
@property (nonatomic, strong) NSString *receiver_id;
@property (nonatomic, strong) NSString *receiver_name;
@property (nonatomic, strong) NSString *receiver_avatar;
//end

@end

NS_ASSUME_NONNULL_END
