//
//  InputFieldPopView.h
//  Folder
//
//  Created by chen on 2020/4/21.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface InputFieldPopView : UIView

@property (nonatomic, strong) NSString *shop_id;
@property (nonatomic, copy) void (^completion)(NSString *text);

-(void)showAnimated;
@end

NS_ASSUME_NONNULL_END
