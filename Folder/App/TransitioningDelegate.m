//
//  TransitioningDelegate.m
//  Folder
//
//  Created by chen on 2020/4/9.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "TransitioningDelegate.h"


@interface TransitioningDelegate ()<UIViewControllerAnimatedTransitioning>
 
@property (nonatomic, assign) BOOL isInInteraction;
@property (nonatomic, assign) BOOL shouldComplete;
@property (nonatomic, strong) UIViewController *viewController;

@end

@implementation TransitioningDelegate

-(instancetype)initWithViewController:(UIViewController *)viewController{
    self = [super init];
    if (self) {
        self.viewController = viewController;
        [self initGesture];
    }
    return self;
}

-(void)initGesture{

    UIScreenEdgePanGestureRecognizer *gesture = [[UIScreenEdgePanGestureRecognizer alloc]initWithTarget:self action:@selector(handleScreenEdgePanDissmiss:)];
    gesture.edges = UIRectEdgeLeft;
    [self.viewController.view addGestureRecognizer:gesture];
}

-(void)handleScreenEdgePanDissmiss:(UIScreenEdgePanGestureRecognizer *)gesture{
    UIGestureRecognizerState state = gesture.state;
    
    CGPoint translation = [gesture translationInView:gesture.view];
    
    if (state == UIGestureRecognizerStateBegan) {
        
        self.isInInteraction = YES;
        [self.viewController dismissViewControllerAnimated:YES completion:nil];
        
    }else if (state == UIGestureRecognizerStateChanged){
        
        CGFloat width = UIScreen.mainScreen.bounds.size.width;
        CGFloat fraction = translation.x / width;
        self.shouldComplete = fraction >= 0.45;
        
        CGPoint velocity = [gesture velocityInView:gesture.view];
        if (velocity.x > 1000) {
            self.shouldComplete = YES;
        }
          
        if (fraction >= 1.0)fraction = 0.99;
        [self updateInteractiveTransition:fraction];
        
    }else{
        
        if (self.isInInteraction && self.shouldComplete) {
            [self finishInteractiveTransition];
        }else{
            [self cancelInteractiveTransition];
        }
        self.isInInteraction = NO;
    }
}

#pragma mark -AnimatedTransitioning
- (NSTimeInterval)transitionDuration:(nullable id <UIViewControllerContextTransitioning>)context{
    return 0.5;
}
 
-(void)animateTransition:(id<UIViewControllerContextTransitioning>)context{
       
    [self dismiss:context];
}

-(void)dismiss:(id<UIViewControllerContextTransitioning>)context{
    
    UIView *from_view = [context viewControllerForKey:UITransitionContextFromViewControllerKey].view;
    UIView *to_view = [context viewControllerForKey:UITransitionContextToViewControllerKey].view;
    
    UIView *black_cover = [[UIView alloc]initWithFrame:UIScreen.mainScreen.bounds];
    black_cover.backgroundColor = [UIColor colorWithWhite:0 alpha:0.5];
    [to_view addSubview:black_cover];
     
    CGFloat height = UIScreen.mainScreen.bounds.size.height;
    UIView *containerView = context.containerView;
    [containerView addSubview:from_view];
    [containerView addSubview:to_view];
    
    [containerView bringSubviewToFront:from_view];

    [UIView animateWithDuration:[self transitionDuration:context] delay:0 options:(UIViewAnimationOptionCurveEaseInOut) animations:^{
        from_view.transform = CGAffineTransformMakeTranslation(0, height);
        to_view.transform = CGAffineTransformIdentity;
        black_cover.alpha = 0;
    } completion:^(BOOL finished) {
        if (![context transitionWasCancelled]) {
            [from_view removeFromSuperview];
        }
        [black_cover removeFromSuperview];
        [context completeTransition:![context transitionWasCancelled]];
    }];
}

#pragma mark -end

#pragma mark -TransitioningDelegate
 
- (nullable id <UIViewControllerAnimatedTransitioning>)animationControllerForDismissedController:(UIViewController *)dismissed{
    return self.isInInteraction ? self : nil;
}

- (nullable id <UIViewControllerInteractiveTransitioning>)interactionControllerForDismissal:(id <UIViewControllerAnimatedTransitioning>)animator{
    return self.isInInteraction ? self : nil;
}

#pragma mark -end

@end
