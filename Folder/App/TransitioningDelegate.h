//
//  TransitioningDelegate.h
//  Folder
//
//  Created by chen on 2020/4/9.
//  Copyright © 2020 CJ. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface TransitioningDelegate: UIPercentDrivenInteractiveTransition<UIViewControllerTransitioningDelegate>

-(instancetype)initWithViewController:(UIViewController*)viewController;

@end

NS_ASSUME_NONNULL_END
