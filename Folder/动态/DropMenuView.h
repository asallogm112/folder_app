//
//  DropMenuView.h
//  Folder
//
//  Created by chen on 2022/7/9.
//  Copyright © 2022 CJ. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DropMenuView : UIView

+(void)showWithArray:(NSArray *)array origin:(CGPoint)origin completion:(void (^)(NSInteger index))completion;

@end

NS_ASSUME_NONNULL_END
