//
//  InteractiveNavigationController.m
//  Nearby
//
//  Created by chen on 2020/3/17.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "InteractiveNavigationController.h"
#import "TransitioningDelegate.h"

@interface InteractiveNavigationController ()<UIGestureRecognizerDelegate,UIViewControllerTransitioningDelegate>

@property (nonatomic, strong) TransitioningDelegate *presentDelegate;

@end

@implementation InteractiveNavigationController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.navigationBarHidden = YES;
    self.modalPresentationStyle = UIModalPresentationFullScreen;
    
    self.interactivePopGestureRecognizer.enabled = NO;
}

-(void)handleNavigationTransition:(id)sender{ //noop: system implements
}

-(instancetype)initWithRootViewController:(UIViewController *)rootViewController{
    self = [super initWithRootViewController:rootViewController];
    if (self) {
        self.presentDelegate = [[TransitioningDelegate alloc] initWithViewController:rootViewController];
        self.transitioningDelegate = self.presentDelegate;
    }
    return self;
}

-(void)pushViewController:(UIViewController *)viewController animated:(BOOL)animated{
    [super pushViewController:viewController animated:animated];
    
    id target = self.interactivePopGestureRecognizer.delegate;
    
    UIScreenEdgePanGestureRecognizer *screenEdgePanGesture = [[UIScreenEdgePanGestureRecognizer alloc]initWithTarget:target action:@selector(handleNavigationTransition:)];
    screenEdgePanGesture.edges = UIRectEdgeLeft;
    screenEdgePanGesture.delegate = self;
    [viewController.view addGestureRecognizer:screenEdgePanGesture];
}

- (BOOL)gestureRecognizerShouldBegin:(UIPanGestureRecognizer *)gestureRecognizer{
    //[self.view endEditing:YES]; //removed at 2021/06/07, chat vc input will bug
    return self.childViewControllers.count > 1;
}

@end
