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
    id target = self.interactivePopGestureRecognizer.delegate;
    
    UIScreenEdgePanGestureRecognizer *screenEdgePanGesture = [[UIScreenEdgePanGestureRecognizer alloc]initWithTarget:target action:@selector(handleNavigationTransition:)];
    screenEdgePanGesture.edges = UIRectEdgeLeft;
    screenEdgePanGesture.delegate = self;
    [self.view addGestureRecognizer:screenEdgePanGesture];
}

-(instancetype)initWithRootViewController:(UIViewController *)rootViewController{
    self = [super initWithRootViewController:rootViewController];
    if (self) {
        self.presentDelegate = [[TransitioningDelegate alloc] initWithViewController:rootViewController];
        self.transitioningDelegate = self.presentDelegate;
    }
    return self;
}

- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)gestureRecognizer{
//    [self.view endEditing:YES]; //removed at 2021/0607, chat vc input
    return self.childViewControllers.count > 1;
}

-(void)handleNavigationTransition:(id)sender{
}

@end
