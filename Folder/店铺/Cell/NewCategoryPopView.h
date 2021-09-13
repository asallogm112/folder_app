//
//  NewCategoryPopView.h
//  Folder
//
//  Created by chen on 2020/4/21.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface NewCategoryPopView : UIView

@property (nonatomic, strong) NSString *shop_id;
@property (nonatomic, copy) void (^callbackBlock)(void);

-(void)showAnimated;
@end

NS_ASSUME_NONNULL_END
