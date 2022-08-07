//
//  GlobalSettingController.m
//  Folder
//
//  Created by chen on 2021/4/9.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "GlobalSettingController.h"
#import "KeyValueTableCell.h"
#import "KeySwitchTableCell.h"
#import "OkHttp.h"
#import "DBTool.h"
#import "LabelCenterTableCell.h"
#import "UserEntity.h"


@interface GlobalSettingController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, strong) NSArray *dataArray;
@end

@implementation GlobalSettingController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    //push_settings 谁可以给我发信息,
    //section_title controls:[title,img_url,is_on,]
    [self.tableview registerNib:[UINib nibWithNibName:@"KeyValueTableCell" bundle:nil] forCellReuseIdentifier:@"KeyValueTableCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"KeySwitchTableCell" bundle:nil] forCellReuseIdentifier:@"KeySwitchTableCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"LabelCenterTableCell" bundle:nil] forCellReuseIdentifier:@"LabelCenterTableCell"];
    
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self fetch_data];
}

-(void)fetch_data{
    
    [OkHttp GET:@"user/global_push_setting_section_list" parameters:@{} success:^(id json) {
        
        self.dataArray = json[@"data"][@"global_push_setting_section_list"];
        [self.tableview reloadData];
        
        NSDictionary *push_setting_dic = json[@"data"][@"global_push_setting"];
        UserEntity.sharedUser.push_setting_dic = push_setting_dic;
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return self.dataArray.count;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    NSArray *section_list = self.dataArray[section];
    
    return section_list.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        NSArray *section_list = self.dataArray[indexPath.section];
        NSDictionary *dic = section_list[indexPath.row];
        
        KeySwitchTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeySwitchTableCell"];
        
        cell.key_label.text = dic[@"key"];
        cell.switch_btn.on = [dic[@"value"] boolValue];
        
        cell.switch_btn.tag = indexPath.section * 10 + indexPath.row;
        [cell.switch_btn addTarget:self action:@selector(switch_btn_changed:) forControlEvents:(UIControlEventValueChanged)];
        
        return cell;
    }
    else if (indexPath.section == 1) {
        
        NSArray *section_list = self.dataArray[indexPath.section];
        NSDictionary *dic = section_list[indexPath.row];
        
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        cell.key_label.text = dic[@"key"];
        cell.value_label.text = [NSString stringWithFormat:@"%@",dic[@"value"]];
        
        return cell;
        
    }else if (indexPath.section == 2){
        
        NSArray *section_list = self.dataArray[indexPath.section];
        NSDictionary *dic = section_list[indexPath.row];
        
        KeySwitchTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeySwitchTableCell"];
        
        cell.key_label.text = dic[@"key"];
        cell.switch_btn.on = [dic[@"value"] boolValue];
        
        cell.switch_btn.tag = indexPath.section * 10 + indexPath.row;
        [cell.switch_btn addTarget:self action:@selector(switch_btn_changed:) forControlEvents:(UIControlEventValueChanged)];
        return cell;
        
    }else if (indexPath.section == 3){
        
        NSArray *section_list = self.dataArray[indexPath.section];
        NSDictionary *dic = section_list[indexPath.row];
        
        LabelCenterTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"LabelCenterTableCell"];
        cell.title_label.text = dic[@"key"];
        cell.title_label.textColor = [UIColor redColor];
        
        return cell;
    }
    
    return [UITableViewCell new];
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 0.1;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    if (indexPath.section == 1 || indexPath.section == 3) {
        
        NSArray *section_list = self.dataArray[indexPath.section];
        NSDictionary *dic = section_list[indexPath.row];
        
        if ([dic[@"key"] containsString:@"谁可以给我发"]) {
            
            [self who_can_chat_me];
            
        }else if ([dic[@"key"] containsString:@"接收消息时间段"]) {
            
            [self receive_msg_time];
            
        }else if ([dic[@"key"] containsString:@"清空"]) {
            
            [self clear_all_msgs];
        }
    }
}


-(void)switch_btn_changed:(UISwitch *)sender{
    NSInteger tag = sender.tag;
    
    NSInteger section = tag / 10;
    NSInteger row = tag % 10;
    
    NSArray *section_list = self.dataArray[section];
    NSDictionary *dic = section_list[row];
    
    BOOL enable = sender.on;
    
    NSString *field = [NSString stringWithFormat:@"%@", dic[@"field"]];
    
    [self update_push_setting:@{field:[NSNumber numberWithInt:enable]}];
}

-(void)who_can_chat_me{
    
    UIAlertController *vc = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:(UIAlertControllerStyleActionSheet)];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"关闭" style:(UIAlertActionStyleCancel) handler:nil]];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"所有人" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
        
        [self update_push_setting:@{@"who_can_chat_me":@"0"}];
    }]];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"我关注的人" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
        
        [self update_push_setting:@{@"who_can_chat_me":@"1"}];
    }]];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"关注我的人" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
        
        [self update_push_setting:@{@"who_can_chat_me":@"2"}];
    }]];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"互相关注的人" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
        
        [self update_push_setting:@{@"who_can_chat_me":@"3"}];
    }]];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"拒绝所有消息" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
        
        [self update_push_setting:@{@"who_can_chat_me":@"4"}];
    }]];
    
    [self presentViewController:vc animated:YES completion:nil];
}

-(void)receive_msg_time{
    
    UIAlertController *vc = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:(UIAlertControllerStyleActionSheet)];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"关闭" style:(UIAlertActionStyleCancel) handler:nil]];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"00:00 - 09:00" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
        
        [self update_push_setting:@{@"receive_msg_begin_time":@"00:00",@"receive_msg_end_time":@"09:00"}];
    }]];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"09:00 - 18:00" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
        
        [self update_push_setting:@{@"receive_msg_begin_time":@"09:00",@"receive_msg_end_time":@"18:00"}];
    }]];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"18:00 - 24:00" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
        
        [self update_push_setting:@{@"receive_msg_begin_time":@"18:00",@"receive_msg_end_time":@"24:00"}];
    }]];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"00:00 - 24:00" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
        
        [self update_push_setting:@{@"receive_msg_begin_time":@"00:00",@"receive_msg_end_time":@"24:00"}];
    }]];
    
    [self presentViewController:vc animated:YES completion:nil];
}

-(void)clear_all_msgs{
    
    UIAlertController *vc = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:(UIAlertControllerStyleActionSheet)];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"关闭" style:(UIAlertActionStyleCancel) handler:nil]];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"清空所有聊天记录" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
        
        [Toast showWithText:@"清空成功" inView:self.view];
        [DBTool clearAllHistory];
        [DBTool deleteAllSessions];
    }]];
    
    [self presentViewController:vc animated:YES completion:nil];
}

-(void)update_push_setting:(NSDictionary *)params{
    
    [OkHttp POST:@"msg/update_global_push_settings" parameters:params success:^(id  _Nonnull json) {
        
        [self fetch_data];
        
    } failure:^(NSError * _Nonnull error) {
        
        [self fetch_data];
    }];
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
@end
