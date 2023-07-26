//
//  AppDelegate.m
//  Nearby
//
//  Created by chen on 2020/2/20.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "AppDelegate.h"
#import "TabBarViewController.h"
#import "InteractiveNavigationController.h"
#import <WXApi.h>

#import <SDWebImage.h>
#import <SDWebImageWebPCoder.h>
#import <BaiduMapAPI_Map/BMKMapComponent.h>
#import <UserNotifications/UserNotifications.h>
#import <Bugly/Bugly.h>
#import "ChatViewController.h"
#import "BMKLocationKit/BMKLocationAuth.h"


@interface AppDelegate ()<WXApiDelegate,UNUserNotificationCenterDelegate>

@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    
    if (@available(iOS 13.0, *)) {
        
    } else {
        TabBarViewController *root = [[TabBarViewController alloc]init];
        InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:root];
        self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
        self.window.rootViewController = navi;
        [self.window makeKeyAndVisible];
    }
    
    //baidu map
    [BMKMapManager setAgreePrivacy:YES];
    [[BMKLocationAuth sharedInstance] setAgreePrivacy:YES];
    //Sgo8cx2KzMXrMOGVqScXB2WqlWxC8SYc company
    //ynDlE9VXVWdrxlfinffu6eB2dgMce8LY myself
    [[BMKMapManager sharedInstance] start:@"Sgo8cx2KzMXrMOGVqScXB2WqlWxC8SYc" generalDelegate:nil];
    
    [[SDImageCodersManager sharedManager] addCoder:[SDImageWebPCoder sharedCoder]];
    [SDImageCacheConfig defaultCacheConfig].maxDiskAge = -1;

    BuglyConfig *config = [[BuglyConfig alloc] init];
    config.unexpectedTerminatingDetectionEnable = YES;
    config.blockMonitorEnable = YES;
    config.symbolicateInProcessEnable = YES;
    [Bugly startWithAppId:@"05c8e5f3ae" config:config];
    
    [UNUserNotificationCenter currentNotificationCenter].delegate = self;
    
    return YES;
}


#pragma mark - UISceneSession lifecycle

- (UISceneConfiguration *)application:(UIApplication *)application configurationForConnectingSceneSession:(UISceneSession *)connectingSceneSession options:(UISceneConnectionOptions *)options API_AVAILABLE(ios(13.0)){
    // Called when a new scene session is being created.
    // Use this method to select a configuration to create the new scene with.
    return [[UISceneConfiguration alloc] initWithName:@"Default Configuration" sessionRole:connectingSceneSession.role];
}


- (void)application:(UIApplication *)application didDiscardSceneSessions:(NSSet<UISceneSession *> *)sceneSessions API_AVAILABLE(ios(13.0)){
    // Called when the user discards a scene session.
    // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
    // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
}

- (BOOL)application:(UIApplication *)app openURL:(NSURL *)url options:(NSDictionary<UIApplicationOpenURLOptionsKey, id> *)options API_AVAILABLE(ios(9.0))
{
    return [WXApi handleOpenURL:url delegate:self];
}

- (void)onResp:(BaseResp*)resp{
    [[NSNotificationCenter defaultCenter] postNotificationName:@"WXAuthCallback" object:resp userInfo:nil];
}

- (void)userNotificationCenter:(UNUserNotificationCenter *)center willPresentNotification:(UNNotification *)notification withCompletionHandler:(void (^)(UNNotificationPresentationOptions options))completionHandler {
    
    completionHandler(UNNotificationPresentationOptionAlert | UNNotificationPresentationOptionSound | UNNotificationPresentationOptionBadge);
}

- (void)userNotificationCenter:(UNUserNotificationCenter *)center didReceiveNotificationResponse:(UNNotificationResponse *)response withCompletionHandler:(void(^)(void))completionHandler{
    
    completionHandler();
    
    UINavigationController *navi = (id)UIApplication.sharedApplication.keyWindow.rootViewController;

    if ([navi.visibleViewController isKindOfClass:[ChatViewController class]]) {
        [navi popViewControllerAnimated:NO];
    }

    UNNotificationContent *content = response.notification.request.content;
    NSDictionary *userInfo = content.userInfo;
    
    ChatViewController *vc = [[ChatViewController alloc]init];
    
    vc.receiver_id = userInfo[@"sender_id"];
    vc.receiver_name = userInfo[@"sender_name"];
    vc.receiver_avatar = userInfo[@"sender_avatar"];
    
    InteractiveNavigationController *show = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
    [navi presentViewController:show animated:YES completion:nil];
}

@end
