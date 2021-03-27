//
//  SessionSettingController.m
//  Folder
//
//  Created by chen on 2021/3/25.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "SessionSettingController.h"

@interface SessionSettingController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;


@end

@implementation SessionSettingController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    //对方信息  消息置顶 消息免打扰 清空聊天记录  举报投诉  加入黑名单 设置备注 电话号码 设置标签  设为星标人物
    
//    self.ta
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return 0;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    return nil;
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

@end
