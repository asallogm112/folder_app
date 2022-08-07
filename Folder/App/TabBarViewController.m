//
//  TabBarViewController.m
//  Nearby
//
//  Created by chen on 2020/3/16.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "TabBarViewController.h"
#import "TabHomeViewController.h"
#import "TabMomentViewController.h"
#import "TabSessionListController.h"
#import "MeViewController.h"
#import "AuthLoginViewController.h"
#import "UserEntity.h"
#import "InteractiveNavigationController.h"
#import "IMClient.h"
#import "DBTool.h"
#import "ChatViewController.h"
#import <UserNotifications/UserNotifications.h>
#import <MJExtension.h>
#import "OkHttp.h"
#import "TabMeViewController_v2.h"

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
    TabHomeViewController *homeVC = [[TabHomeViewController alloc]init];
    homeVC.tabBarItem.title = @"首页";
    [homeVC.tabBarItem setTitlePositionAdjustment:UIOffsetMake(0, -15)];
    
    TabMomentViewController *momentVC = [[TabMomentViewController alloc]init];
    momentVC.tabBarItem.title = @"动态";
    [momentVC.tabBarItem setTitlePositionAdjustment:UIOffsetMake(0, -15)];
    
    TabSessionListController *sessionVC = [[TabSessionListController alloc]init];
    sessionVC.tabBarItem.title = @"消息";
    [sessionVC.tabBarItem setTitlePositionAdjustment:UIOffsetMake(0, -15)];
    
    TabMeViewController_v2 *meVC = [[TabMeViewController_v2 alloc]init];
    meVC.tabBarItem.title = @"我的";
    [meVC.tabBarItem setTitlePositionAdjustment:UIOffsetMake(0, -15)];
    
    NSArray *vcs = @[homeVC, momentVC, sessionVC, meVC];
    self.viewControllers = vcs;
}

- (BOOL)tabBarController:(UITabBarController *)tabBarController shouldSelectViewController:(UIViewController *)viewController{
      
    if ([viewController isKindOfClass:[TabSessionListController class]]) {
        if (UserEntity.isLogin == NO) {
            
            [self gotoLogin];
            
            return NO;
        }
    }else if ([viewController isKindOfClass:[TabMeViewController_v2 class]]) {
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

-(void)didReceivePacket:(BasePacket *)pkt packetType:(PacketType)packetType{
    if (packetType == PacketType_Chat) {
        
        ChatPacket *msg = (ChatPacket *)pkt;
        [self update_badge];
        
        UINavigationController *navi = (id)UIApplication.sharedApplication.keyWindow.rootViewController;
        
        UIViewController *vc = navi.visibleViewController;
        
        if ([vc isKindOfClass:[self class]] == NO && [vc isKindOfClass:[ChatViewController class]] == NO ) {
            
            NSDictionary *push_setting_dic = UserEntity.sharedUser.push_setting_dic;
            
            if ([push_setting_dic[@"new_msg_banner_enable"] boolValue]) {
                
                UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc]init];
                content.title = msg.sender_name;
                
                if (msg.msg_type == MsgType_Text) {
                    content.subtitle = ((ChatPacket_Text *)msg).text;
                }else if (msg.msg_type == MsgType_Image) {
                    content.subtitle = @"[图片]";
                }else if (msg.msg_type == MsgType_Audio) {
                    content.subtitle = @"[语音]";
                }else if (msg.msg_type == MsgType_Video) {
                    content.subtitle = @"[视频]";
                }else if (msg.msg_type == MsgType_Location) {
                    content.subtitle = @"[位置]";
                }
                content.userInfo = [msg mj_keyValues];
                
                if ([push_setting_dic[@"new_msg_sound_enable"] boolValue]) {
                    content.sound = [UNNotificationSound defaultSound];
                }
                
                UNTimeIntervalNotificationTrigger *trigger = [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:1 repeats:NO];
                
                UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:msg.sender_id content:content trigger:trigger];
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
    if (UserEntity.isLogin) {
        int all_session_unread_count = [DBTool all_session_unread_count];
        if (all_session_unread_count > 0) { //更新badge_view
            self.badge_label.hidden = NO;
            self.badge_label.text = [NSString stringWithFormat:@"%d",all_session_unread_count];
        }else{
            self.badge_label.hidden = YES;
        }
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
        CGFloat size = 20;
        CGFloat average = screen_width / self.viewControllers.count;
        CGFloat x = average * 3 - size - 5;
        CGFloat y = 3 ;
        _badge_label = [[UILabel alloc]initWithFrame:CGRectMake(x, y, size, size)];
        _badge_label.backgroundColor = [UIColor colorWithRed:247/255.0 green:94/255.0 blue:88/255.0 alpha:1];
        _badge_label.textColor = [UIColor whiteColor];
        _badge_label.font = [UIFont systemFontOfSize:10];
        _badge_label.layer.masksToBounds = YES;
        _badge_label.layer.cornerRadius = size / 2 ;
        _badge_label.textAlignment = NSTextAlignmentCenter;
        _badge_label.hidden = YES;
    }
    return _badge_label;
}

@end
