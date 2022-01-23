//
//  TabBarViewController.m
//  Nearby
//
//  Created by chen on 2020/3/16.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "TabBarViewController.h"
#import "HomeViewController.h"
#import "MomentViewController.h"
#import "SeesionListController.h"
#import "MeViewController.h"
#import "AuthLoginViewController.h"
#import "UserEntity.h"
#import "InteractiveNavigationController.h"
#import "IMClient.h"
#import "DBTool.h"
#import "ChatViewController.h"
#import <UserNotifications/UserNotifications.h>
#import <MJExtension.h>
#import "HttpClient.h"

@interface TabBarViewController ()<UITabBarControllerDelegate,IMClientDelegate>

@property (nonatomic, strong) UIView *selected_indicator; //底部下划线
@property (nonatomic, strong) UILabel *badge_label; //msg badge

@end

@implementation TabBarViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.tabBar.tintColor = [UIColor redColor];
    self.tabBar.translucent = NO;
    self.delegate = self;
    
    [[UITabBarItem appearance] setTitleTextAttributes:@{NSFontAttributeName:[UIFont boldSystemFontOfSize:17]} forState:(UIControlStateNormal)];
    
    UIImage *img = [UIImage new];
    [[UITabBar appearance] setShadowImage:img];
    [[UITabBar appearance] setBackgroundColor:[UIColor whiteColor]];
    [[UITabBar appearance] setBackgroundImage:img];
    
    //tabbar顶部黑线
    UIView *top_line_view = [[UIView alloc]initWithFrame:CGRectMake(0, 0, UIScreen.mainScreen.bounds.size.width, 0.5)];
    
    //CGFloat rgb = 234/255.0f;
    top_line_view.backgroundColor = [UIColor colorNamed:@"line_234_222"];
    [self.tabBar addSubview:top_line_view];
       
    [self initControllers];

    [self.tabBar addSubview:self.selected_indicator];
    
    [self.tabBar addSubview:self.badge_label];
    
    [IMClient.sharedClient addDelegate:self];
    
    [UserEntity update_user_push_setting];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    if (UserEntity.isLogin == NO) {
        return;
    }
    [self update_badge];
    [IMClient.sharedClient connectToServer];
}
 
-(void)initControllers{
    HomeViewController *home = [[HomeViewController alloc]init];
    home.tabBarItem.title = @"首页";
    [home.tabBarItem setTitlePositionAdjustment:UIOffsetMake(0, -15)];
    
    MomentViewController *moments = [[MomentViewController alloc]init];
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
        if (UserEntity.isLogin == NO) {
            
            [self gotoLogin];
            
            return NO;
        }
    }else if ([viewController isKindOfClass:[MeViewController class]]) {
        if (UserEntity.isLogin == NO) {
            
            [self gotoLogin];
            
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
    CGFloat y = 49 - self.selected_indicator.frame.size.height ;
    self.selected_indicator.center = CGPointMake(x, y);
}

-(void)didReceivePacket:(AbstractPacket *)packet packetType:(PacketType)packetType{
    if (packetType == PacketType_Chat) {
        [self update_badge];
        
        UINavigationController *navi = (id)UIApplication.sharedApplication.keyWindow.rootViewController;
        
        UIViewController *vc = navi.visibleViewController;
        
        if ([vc isKindOfClass:[self class]] == NO && [vc isKindOfClass:[ChatViewController class]] == NO ) {
            
            NSDictionary *push_setting_dic = UserEntity.sharedUser.push_setting_dic;
            
            if ([push_setting_dic[@"new_msg_banner_enable"] boolValue]) {
                ChatMsgPacket *chat_msg = (ChatMsgPacket *)packet;
                
                UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc]init];
                content.title = chat_msg.sender_name;
                content.body = chat_msg.text;
                content.userInfo = [chat_msg mj_keyValues];
                
                if ([push_setting_dic[@"new_msg_sound_enable"] boolValue]) {
                    content.sound = [UNNotificationSound defaultSound];
                }
                
                UNTimeIntervalNotificationTrigger *trigger = [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:1 repeats:NO];
                
                UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:chat_msg.sender_id content:content trigger:trigger];
                [[UNUserNotificationCenter currentNotificationCenter] addNotificationRequest:request withCompletionHandler:nil];
            }
        }
    }
}

-(void)gotoLogin{
    AuthLoginViewController *vc = [[AuthLoginViewController alloc]init];
    InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
    
    [self presentViewController:navi animated:YES completion:nil];
}

-(void)update_badge{
    int all_session_unread_count = [DBTool all_session_unread_count];
    if (all_session_unread_count > 0) { //更新badge_view
        self.badge_label.hidden = NO;
        self.badge_label.text = [NSString stringWithFormat:@"%d",all_session_unread_count];
    }else{
        self.badge_label.hidden = YES;
    }
}

-(UIView *)selected_indicator{
    if (_selected_indicator == nil) {
        CGFloat height = 4;
        _selected_indicator = [[UIView alloc]initWithFrame:CGRectMake(0, 0, 44, height)];
        CGFloat width = UIScreen.mainScreen.bounds.size.width;
        CGFloat average = width / self.viewControllers.count;
        CGFloat x = average / 2;
        CGFloat y = 49 - height;
        _selected_indicator.center = CGPointMake(x, y);
        _selected_indicator.backgroundColor = [UIColor redColor];
    }
    return _selected_indicator;
}

-(UILabel *)badge_label{
    if (_badge_label == nil) {
        CGFloat screen_width = UIScreen.mainScreen.bounds.size.width;
        CGFloat width = 20;
        CGFloat height = 20;
        CGFloat average = screen_width / self.viewControllers.count;
        CGFloat x = average * 3 - width - 5;
        CGFloat y = 3.5 ;
        _badge_label = [[UILabel alloc]initWithFrame:CGRectMake(x, y, width, height)];
        _badge_label.backgroundColor = [UIColor colorWithRed:247/255.0 green:94/255.0 blue:88/255.0 alpha:1];
        _badge_label.textColor = [UIColor whiteColor];
        _badge_label.font = [UIFont systemFontOfSize:10];
        _badge_label.layer.masksToBounds = YES;
        _badge_label.layer.cornerRadius = width / 2 ;
        _badge_label.textAlignment = NSTextAlignmentCenter;
        _badge_label.hidden = YES;
    }
    return _badge_label;
}

@end
