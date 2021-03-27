//
//  SeesionListController.m
//  NettyTest
//
//  Created by chen on 2019/12/31.
//  Copyright © 2019 CJ. All rights reserved.
//

#import "SeesionListController.h"
#import <FMDB.h>
#import <MJExtension.h>
#import "IMClient.h"
#import "ChatViewController.h"
#import "SessionItemCell.h"
#import "UserEntity.h"
#import <AVKit/AVKit.h>
#import "Utils.h"
#import "DBTool.h"
#import "ChatSession.h"
#import <UserNotifications/UserNotifications.h>

@interface SeesionListController ()<IMClientDelegate,UITableViewDataSource,UITableViewDelegate>
 
@property (nonatomic, strong) NSMutableArray *idArray;
@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (nonatomic, strong) NSMutableDictionary *sessionsDic;
@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *indicator_view;

@end

@implementation SeesionListController

- (void)viewDidLoad {
    [super viewDidLoad];
        
    [self requestRemoteNotification];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"SessionItemCell" bundle:nil] forCellReuseIdentifier:@"SessionItemCell"];
       
    [IMClient.sharedClient addObserver:self forKeyPath:@"connectionState" options:(NSKeyValueObservingOptionNew) context:nil];
    [self im_connection_state];
    [[IMClient sharedClient] addDelegate:self];
      
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    self.sessionsDic = [DBTool allSessions];
    [self.tableview reloadData];
}
 
-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.sessionsDic.allKeys.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    SessionItemCell *cell=[tableView dequeueReusableCellWithIdentifier:@"SessionItemCell"];
    
    NSString *key = self.sessionsDic.allKeys[indexPath.row];
    ChatSession * session = self.sessionsDic[key];
    
    [cell fill_view:session];
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
     
    ChatViewController *vc=[[ChatViewController alloc]init];
    NSString *key = self.sessionsDic.allKeys[indexPath.row];
    ChatMsgPacket *msg = self.sessionsDic[key];
    
    if ([msg.sender_id isEqualToString:UserEntity.sharedUser.user_id]) { //我自己发的
        vc.receiver_id = msg.receiver_id;
        vc.receiver_name = msg.receiver_name;
        vc.receiver_avatar = msg.receiver_avatar;
    }else{
        vc.receiver_id = msg.sender_id;
        vc.receiver_name = msg.sender_name;
        vc.receiver_avatar = msg.sender_avatar;
    }
    [self.navigationController pushViewController:vc animated:YES];
}

-(BOOL)tableView:(UITableView *)tableView canEditRowAtIndexPath:(NSIndexPath *)indexPath{
    return YES;
}

- (UITableViewCellEditingStyle)tableView:(UITableView *)tableView editingStyleForRowAtIndexPath:(NSIndexPath *)indexPath{
    return UITableViewCellEditingStyleDelete;
}

#pragma mark IMClientDelegate
-(void)didReceivePacket:(AbstractPacket *)packet packetType:(PacketType)packetType{
        
    self.sessionsDic = [DBTool allSessions];
    [self.tableview reloadData];
}

-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context{
    [self im_connection_state];
}

//title状态
-(void)im_connection_state{
     
    [self.indicator_view stopAnimating];
    if (IMClient.sharedClient.connectionState == ConnectionState_Connecting){
        self.title_label.text = @"连接中..";
        [self.indicator_view startAnimating];
    }else if (IMClient.sharedClient.connectionState == ConnectionState_Connected){
        self.title_label.text = @"消息";
    }else{
        self.title_label.text = @"消息(未连接)";
    }
}
  
-(void)requestRemoteNotification{
    
    if (@available(iOS 10.0, *)) {
        UNAuthorizationOptions options = UNAuthorizationOptionAlert | UNAuthorizationOptionBadge ;
        [[UNUserNotificationCenter currentNotificationCenter] requestAuthorizationWithOptions:options completionHandler:^(BOOL granted, NSError * _Nullable error) {
            
        }];
    } else {
        
        #pragma clang diagnostic push
        #pragma clang diagnostic ignored "-Wdeprecated"
         
        UIUserNotificationSettings *settings = [UIUserNotificationSettings settingsForTypes:
                                                (UIUserNotificationTypeAlert | UIUserNotificationTypeBadge | UIUserNotificationTypeSound) categories:nil];
        [UIApplication.sharedApplication registerUserNotificationSettings:settings];
        #pragma clang diagnostic pop
    }
    [UIApplication.sharedApplication registerForRemoteNotifications];
}
@end
