//
//  SeesionListController.m
//  NettyTest
//
//  Created by chen on 2019/12/31.
//  Copyright © 2019 CJ. All rights reserved.
//

#import "SeesionListController.h"

#import <MJExtension.h>
#import "IMClient.h"
#import "ChatViewController.h"
#import "SessionListCell_Item.h"
#import "UserEntity.h"
#import <AVKit/AVKit.h>
#import "Utils.h"
#import "DBTool.h"

#import <UserNotifications/UserNotifications.h>
#import "GlobalSettingController.h"
#import "SessionListCell_System.h"


@interface SeesionListController ()<IMClientDelegate,UITableViewDataSource,UITableViewDelegate>
 
@property (nonatomic, strong) NSMutableArray *idArray;
@property (weak, nonatomic) IBOutlet UILabel *title_label;
@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, strong) NSMutableArray *sessionArray;
@property (weak, nonatomic) IBOutlet UIActivityIndicatorView *indicator_view;

@end

@implementation SeesionListController

- (void)viewDidLoad {
    [super viewDidLoad];
        
    [self requestRemoteNotification];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"SessionListCell_Item" bundle:nil] forCellReuseIdentifier:@"SessionListCell_Item"];
    [self.tableview registerNib:[UINib nibWithNibName:@"SessionListCell_System" bundle:nil] forCellReuseIdentifier:@"SessionListCell_System"];

    [IMClient.sharedClient addObserver:self forKeyPath:@"connectionState" options:(NSKeyValueObservingOptionNew) context:nil];
    [self update_im_state_label];
    [[IMClient sharedClient] addDelegate:self];
      
}

//这两个方法有啥区别 ? TODO ?
-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    if (self.sessionArray == nil) {
        self.sessionArray = [DBTool allSessions];
        [self.tableview reloadData];
    }
}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    
    self.sessionArray = [DBTool allSessions];
    [self.tableview reloadData];
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 2;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if (section == 0) { //3 个 按钮 cell
        return 1;
    }
    return self.sessionArray.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        SessionListCell_System *cell = [tableView dequeueReusableCellWithIdentifier:@"SessionListCell_System"];
        
        [cell.btn_1 addTarget:self action:@selector(system_notify_clicked:) forControlEvents:(UIControlEventTouchUpInside)];
        [cell.btn_2 addTarget:self action:@selector(system_notify_clicked:) forControlEvents:(UIControlEventTouchUpInside)];
        [cell.btn_3 addTarget:self action:@selector(system_notify_clicked:) forControlEvents:(UIControlEventTouchUpInside)];
        
        return cell;
    }else{
        SessionListCell_Item *cell = [tableView dequeueReusableCellWithIdentifier:@"SessionListCell_Item"];
        
        ChatSession * session = self.sessionArray[indexPath.row];
        
        [cell fill_view:session];
        
        cell.leftBtn.tag = indexPath.row;
        cell.rightBtn.tag = indexPath.row;
        
        [cell.leftBtn addTarget:self action:@selector(stick_to_top:) forControlEvents:(UIControlEventTouchUpInside)];
        [cell.rightBtn addTarget:self action:@selector(delete_session:) forControlEvents:(UIControlEventTouchUpInside)];
        
        return cell;
    }
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) { //notify
        return;
    }
    
    ChatViewController *vc = [[ChatViewController alloc]init];
    
    ChatSession * session = self.sessionArray[indexPath.row];
    
    if ([session.sender_id isEqualToString:UserEntity.sharedUser.user_id]) { //我自己发的
        vc.receiver_id = session.receiver_id;
        vc.receiver_name = session.receiver_name;
        vc.receiver_avatar = session.receiver_avatar;
    }else{
        vc.receiver_id = session.sender_id;
        vc.receiver_name = session.sender_name;
        vc.receiver_avatar = session.sender_avatar;
    }
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)system_notify_clicked:(UIButton *)sender{
    
    NSInteger index = sender.tag;
    
    if (index == 0) {
        
    }else if (index == 1){
        
    }else if (index == 2){
        
    }
}

-(void)stick_to_top:(UIButton *)sender{
    
    NSInteger index = sender.tag;
    
    ChatSession *session = self.sessionArray[index];
    [DBTool stick_to_top:session.msg_id];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        self.sessionArray = DBTool.allSessions;
        [self.tableview reloadData];
    });
}

-(void)delete_session:(UIButton *)sender{
    
    NSInteger index = sender.tag;
    
    ChatSession *session = self.sessionArray[index];
    [DBTool deleteSessionById:session.msg_id];
    
    NSString *dui_fang_id;
    if ([session.sender_id isEqualToString:UserEntity.sharedUser.user_id]) {
        dui_fang_id = session.receiver_id;
    }else{
        dui_fang_id = session.sender_id;
    }
    [DBTool clearSessionById:dui_fang_id];
    
    [self.sessionArray removeObject:session];
    [self.tableview reloadData];
}

#pragma mark IMClientDelegate
-(void)didReceivePacket:(AbstractPacket *)packet packetType:(PacketType)packetType{
        
    self.sessionArray = [DBTool allSessions];
    [self.tableview reloadData];
}

-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context{
    [self update_im_state_label];
}

//title状态
-(void)update_im_state_label{
     
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.indicator_view stopAnimating];
        if (IMClient.sharedClient.connectionState == ConnectionState_Connecting){
            self.title_label.text = @"连接中..";
            [self.indicator_view startAnimating];
        }else if (IMClient.sharedClient.connectionState == ConnectionState_Connected){
            self.title_label.text = @"消息";
        }else{
            self.title_label.text = @"消息(未连接)";
        }
    });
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

- (IBAction)mark_all_read:(id)sender {
}

- (IBAction)setting:(id)sender {
    GlobalSettingController *vc = [[GlobalSettingController alloc]init];
    [self.navigationController pushViewController:vc animated:YES];
}

@end
