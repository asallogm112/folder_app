//
//  TabBarViewController.m
//  Nearby
//
//  Created by chen on 2020/3/16.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "TabBarViewController.h"
#import "HomeViewController.h"
#import "MomentsViewController.h"
#import "SeesionListController.h"
#import "MeViewController.h"
#import "AuthLoginViewController.h"
#import "UserEntity.h"
#import "InteractiveNavigationController.h"
#import "IMClient.h"
#import "DBTool.h"

@interface TabBarViewController ()<UITabBarControllerDelegate,IMClientDelegate>

@property (nonatomic, strong) UIView *underline; //底部下划线
@property (nonatomic, strong) UILabel *badge_label; //msg badge

@end

@implementation TabBarViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.tabBar.tintColor = [UIColor redColor];
    self.delegate = self;
    
    [[UITabBarItem appearance] setTitleTextAttributes:@{NSFontAttributeName:[UIFont boldSystemFontOfSize:17]} forState:(UIControlStateNormal)];
    
    if (@available(iOS 13.0, *)) {
        UIImage *img = [UIImage new];
        UITabBarAppearance *tabBarAppearance = self.tabBar.standardAppearance;
        tabBarAppearance.shadowImage = img;
        tabBarAppearance.backgroundImage = img;
        tabBarAppearance.backgroundColor = [UIColor whiteColor];
    } else {
        UIImage *img = [UIImage new];
        [[UITabBar appearance] setShadowImage:img];
        [[UITabBar appearance] setBackgroundColor:[UIColor whiteColor]];
        [[UITabBar appearance] setSelectionIndicatorImage:img];
        [[UITabBar appearance] setBackgroundImage:img];
    }
     
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    UIView *top_seperator = [[UIView alloc]initWithFrame:CGRectMake(0, 0, width, 0.5f)]; //tabbar顶部黑线
    CGFloat rgb = 234/255.0f;
    top_seperator.backgroundColor = [UIColor colorWithRed:rgb green:rgb blue:rgb alpha:1];
    [self.tabBar addSubview:top_seperator];
       
    [self initControllers];

    [self.tabBar addSubview:self.underline];
    
    [self.tabBar addSubview:self.badge_label];
    
    [IMClient.sharedClient addDelegate:self];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self update_badge];
    [IMClient.sharedClient connectToServer];
}
 
-(void)initControllers{
    HomeViewController *home = [[HomeViewController alloc]init];
    home.tabBarItem.title = @"首页";
    [home.tabBarItem setTitlePositionAdjustment:UIOffsetMake(0, -15)];
    
    MomentsViewController *moments = [[MomentsViewController alloc]init];
    moments.tabBarItem.title = @"动态";
    [moments.tabBarItem setTitlePositionAdjustment:UIOffsetMake(0, -15)];
    
    SeesionListController *sessions = [[SeesionListController alloc]init];
    sessions.tabBarItem.title = @"消息";
    [sessions.tabBarItem setTitlePositionAdjustment:UIOffsetMake(0, -15)];
    
    MeViewController *me = [[MeViewController alloc]init];
    me.tabBarItem.title = @"我的";
    [me.tabBarItem setTitlePositionAdjustment:UIOffsetMake(0, -15)];
    
    NSArray *vcs = @[home,moments,sessions,me];
    self.viewControllers = vcs;
}

- (BOOL)tabBarController:(UITabBarController *)tabBarController shouldSelectViewController:(UIViewController *)viewController{
      
    if ([viewController isKindOfClass:[SeesionListController class]]) {
        if (!UserEntity.isLogin) {
            
            [self toLogin];
            
            return NO;
        }
    }else if ([viewController isKindOfClass:[MeViewController class]]) {
        if (!UserEntity.isLogin) {
            
            [self toLogin];
            
            return NO;
        }
    }
    return YES;
}

- (void)tabBarController:(UITabBarController *)tabBarController didSelectViewController:(UIViewController *)vc{
    NSUInteger index = [self.viewControllers indexOfObject:vc];
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    CGFloat average = width / self.viewControllers.count;
    CGFloat x = index * average + average / 2;
    CGFloat y = 49 - self.underline.frame.size.height ;
    self.underline.center = CGPointMake(x, y);
}

-(void)didReceivePacket:(AbstractPacket *)packet packetType:(PacketType)packetType{
    if (packetType == PacketType_Chat) {
        [self update_badge];
    }
}

-(void)toLogin{
    AuthLoginViewController *vc = [[AuthLoginViewController alloc]init];
    InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
    
    [self presentViewController:navi animated:YES completion:nil];
}

-(void)update_badge{
    int all_unread_count = [DBTool all_unread_count];
    if (all_unread_count > 0) { //更新badge_view
        self.badge_label.hidden = NO;
        self.badge_label.text = [NSString stringWithFormat:@"%d",all_unread_count];
    }else{
        self.badge_label.hidden = YES;
    }
}

-(UIView *)underline{
    if (_underline == nil) {
        CGFloat height = 4;
        _underline = [[UIView alloc]initWithFrame:CGRectMake(0, 0, 44, height)];
        CGFloat width = UIScreen.mainScreen.bounds.size.width;
        CGFloat average = width / self.viewControllers.count;
        CGFloat x = average / 2;
        CGFloat y = 49 - height;
        _underline.center = CGPointMake(x, y);
        _underline.backgroundColor = [UIColor redColor];
    }
    return _underline;
}

-(UILabel *)badge_label{
    if (_badge_label == nil) {
        CGFloat screen_width = UIScreen.mainScreen.bounds.size.width;
        CGFloat width = 20;
        CGFloat height = 20;
        CGFloat average = screen_width / self.viewControllers.count;
        CGFloat x = average * 3 - width - 10;
        CGFloat y = 2 ;
        _badge_label = [[UILabel alloc]initWithFrame:CGRectMake(x, y, width, height)];
        _badge_label.backgroundColor = [UIColor colorWithRed:247/255.f green:94/255.f blue:88/255.f alpha:1];
        _badge_label.textColor = [UIColor whiteColor];
        _badge_label.font = [UIFont systemFontOfSize:12];
        _badge_label.layer.masksToBounds = YES;
        _badge_label.layer.cornerRadius = width / 2 ;
        _badge_label.textAlignment = NSTextAlignmentCenter;
        _badge_label.hidden = YES;
    }
    return _badge_label;
}

@end
