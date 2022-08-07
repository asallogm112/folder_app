//
//  SessionSettingController.m
//  Folder
//
//  Created by chen on 2021/3/25.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "SessionSettingController.h"

#import "GoodsInfoShopCell.h"
#import "KeyValueTableCell.h"
#import "KeySwitchTableCell.h"
#import "DBTool.h"
#import "UserEntity.h"
#import "OkHttp.h"
#import <SDWebImage.h>
#import "ReportFeedbackController.h"
#import "TextFieldController.h"
#import "ShopViewController.h"
#import "LabelCenterTableCell.h"
#import "UserPageController.h"
#import "InteractiveNavigationController.h"
#import "ShopTabController.h"
#import "ChatSession.h"

@interface SessionSettingController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, strong) NSDictionary *data_dic;
@end

@implementation SessionSettingController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    //对方信息  消息置顶 消息免打扰 加入黑名单 || 设置备注 清空聊天记录 举报投诉 (pending: 电话号码  设为星标人物)
    
    [self.tableview registerNib:[UINib nibWithNibName:@"GoodsInfoShopCell" bundle:nil] forCellReuseIdentifier:@"GoodsInfoShopCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"KeyValueTableCell" bundle:nil] forCellReuseIdentifier:@"KeyValueTableCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"KeySwitchTableCell" bundle:nil] forCellReuseIdentifier:@"KeySwitchTableCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"LabelCenterTableCell" bundle:nil] forCellReuseIdentifier:@"LabelCenterTableCell"];

}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self fetch_data];
}

-(void)fetch_data{
    
    [OkHttp GET:@"msg/get_session_settings" parameters:@{@"other_id":self.receiver_id} success:^(id  _Nonnull json) {
        
        self.data_dic = json[@"data"];
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 4;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if (section == 0) {
        
        return 1;
    }else if (section == 1){
        
        return 3;
    }else if (section == 2){
        
        return 2;
    }else{

        return 1;
    }
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 0.01;
}

-(CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    return 10;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        
        GoodsInfoShopCell *cell = [tableView dequeueReusableCellWithIdentifier:@"GoodsInfoShopCell"];
        
        [cell.avatar_image sd_setImageWithURL:[NSURL URLWithString:self.receiver_avatar] placeholderImage:nil];
        
        cell.name_label.text = self.receiver_name;
        
        if ([self.data_dic[@"is_shop"] boolValue] == YES) {
            cell.sub_label.text = @"TA的店铺";
        }else{
            cell.sub_label.text = @"TA的主页";
        }
        
        return cell;
        
    }else if (indexPath.section == 1) {
        
        KeySwitchTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeySwitchTableCell"];
        cell.switch_btn.tag = indexPath.row;
        [cell.switch_btn addTarget:self action:@selector(switch_btn_changed:) forControlEvents:(UIControlEventValueChanged)];
        
        if (indexPath.row == 0) {
            
            cell.key_label.text = @"置顶聊天";
            cell.switch_btn.on = [self.data_dic[@"sticky_on_top"] boolValue];
            
            return cell;
        }else if (indexPath.row == 1) {
            
            cell.key_label.text = @"消息免打扰";
            cell.switch_btn.on = [self.data_dic[@"mute_is_on"] boolValue];
            
            return cell;
            
        }else if (indexPath.row == 2) {
            
            cell.key_label.text = @"加入黑名单";
            cell.switch_btn.on = [self.data_dic[@"is_in_blacklist"] boolValue];
            
            return cell;
        }
        
    }else if (indexPath.section == 2) { //设置备注 清空聊天记录 举报投诉
        
        if (indexPath.row == 0) {
            KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
            cell.key_label.text = @"设置备注";
            cell.value_label.text = self.data_dic[@"alias"];
            
            return cell;
            
        }else if (indexPath.row == 1) {
            
            KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
            cell.key_label.text = @"举报投诉";
            cell.value_label.text = @"";
            
            return cell;
            
        }
    }else if (indexPath.section == 3){
        
        LabelCenterTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"LabelCenterTableCell"];
        cell.title_label.text = @"清空聊天记录";
        cell.title_label.textColor = [UIColor redColor];
        
        return cell;
    }
    return [UITableViewCell new];
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    if (indexPath.section == 0) {
        
        if ([self.data_dic[@"is_shop"] boolValue] == YES) { //to shop vc
            
            ShopTabController *vc = [[ShopTabController alloc]init];
            vc.shop_id = self.receiver_id;
            
            InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
            [self presentViewController:navi animated:YES completion:nil];
        }else{ //user page
            
            UserPageController *vc = [[UserPageController alloc]init];
            vc.user_id = self.receiver_id;
            [self.navigationController pushViewController:vc animated:YES];
        }
        
    }else if (indexPath.section == 2) {
        if (indexPath.row == 0) { //alias
            
            TextFieldController *vc = [[TextFieldController alloc]init];
            vc.inputted_text = self.data_dic[@"alias"];
            vc.title_label_text = @"设置备注";
            
            [self.navigationController pushViewController:vc animated:YES];
            
            vc.completion = ^(NSString * _Nonnull text) {
                
                [self update_session_settings:@{@"alias":text}];
            };
            
        }else if (indexPath.row == 1){ //report
            
            ReportFeedbackController *vc = [[ReportFeedbackController alloc]init];
            
            [self.navigationController pushViewController:vc animated:YES];
            
        }
    }else if (indexPath.section == 3){ //clear history
        
        UIAlertController *vc = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:(UIAlertControllerStyleActionSheet)];
        
        [vc addAction:[UIAlertAction actionWithTitle:@"清空聊天记录" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
            [[NSNotificationCenter defaultCenter] postNotificationName:@"clearCurrentSession" object:nil];
            ChatSession *session = [ChatSession new];
            session.sender_id = UserEntity.sharedUser.user_id;
            session.receiver_id = self.receiver_id;
            [DBTool clearSession:session];
            [Toast showWithText:@"清空成功" inView:self.view];
        }]];
        [vc addAction:[UIAlertAction actionWithTitle:@"取消" style:(UIAlertActionStyleCancel) handler:nil]];
        [self presentViewController:vc animated:YES completion:nil];
    }
}

-(void)switch_btn_changed:(UISwitch *)sender{
    NSInteger tag = sender.tag;
    
    BOOL enable = sender.on;
    
    NSString *field = @"";
    if (tag == 0) {
        field = @"sticky_on_top";
    }else if (tag == 1){
        field = @"mute_is_on";
    }else if (tag == 2){
        field = @"is_in_blacklist";
    }
    [self update_session_settings:@{field:[NSNumber numberWithInt:enable]}];
}

-(void)update_session_settings:(NSDictionary *)params{
    
    NSMutableDictionary *parameters = [[NSMutableDictionary alloc]initWithDictionary:params];
    [parameters addEntriesFromDictionary:@{@"other_id":self.receiver_id}];
    
    [OkHttp POST:@"msg/update_session_settings" parameters:parameters success:^(id  _Nonnull json) {
        
        [self fetch_data];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

@end
