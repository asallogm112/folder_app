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
#import "ReportViewController.h"

@interface SessionSettingController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;


@end

@implementation SessionSettingController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    //对方信息  消息置顶 消息免打扰 加入黑名单 || 设置备注 清空聊天记录 举报投诉 (pending: 电话号码  设为星标人物)
    
    [self.tableview registerNib:[UINib nibWithNibName:@"GoodsInfoShopCell" bundle:nil] forCellReuseIdentifier:@"GoodsInfoShopCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"KeyValueTableCell" bundle:nil] forCellReuseIdentifier:@"KeyValueTableCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"KeySwitchTableCell" bundle:nil] forCellReuseIdentifier:@"KeySwitchTableCell"];

}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 3;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if (section == 0) {
        return 1;
    }else if (section == 1){
        return 3;
    }
    return 3;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        
        GoodsInfoShopCell *cell = [tableView dequeueReusableCellWithIdentifier:@"GoodsInfoShopCell"];
        
        cell.name_label.text = @"安妮的健康路径";
        cell.sub_label.text = @"第三方的杜莎夫人";
        
        return cell;
        
    }else if (indexPath.section == 1) {
        
        if (indexPath.row == 0) {
            KeySwitchTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeySwitchTableCell"];
            
            cell.key_label.text = @"置顶聊天";
            
            return cell;
        }else if (indexPath.row == 1) {
            
            KeySwitchTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeySwitchTableCell"];
            cell.key_label.text = @"消息免打扰";
            
            return cell;
            
        }else if (indexPath.row == 2) {
            
            KeySwitchTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeySwitchTableCell"];
            cell.key_label.text = @"加入黑名单";
            
            return cell;
            
        }
        
    }else if (indexPath.section == 2) { //设置备注 清空聊天记录 举报投诉
        
        if (indexPath.row == 0) {
            KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
            cell.key_label.text = @"设置备注";
            cell.value_label.text = @"耐克";
            
            return cell;
            
        }else if (indexPath.row == 1) {
            
            KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
            cell.key_label.text = @"举报投诉";
            cell.value_label.text = @"";
            
            return cell;
            
        }else if (indexPath.row == 2) {
            
            KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
            cell.key_label.text = @"清空聊天记录";
            cell.value_label.text = @"";
            
            return cell;
            
        }
    }
    return [UITableViewCell new];
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 0.01;
}

-(CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    return 12;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    if (indexPath.section == 2) {
        if (indexPath.row == 0) { //alias
            
            
        }else if (indexPath.row == 1){ //report
            
            ReportViewController *vc = [[ReportViewController alloc]init];
            
            [self.navigationController pushViewController:vc animated:YES];
            
        }else if (indexPath.row == 2){ //clear history
            
            UIAlertController *vc = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:(UIAlertControllerStyleActionSheet)];
            
            [vc addAction:[UIAlertAction actionWithTitle:@"清空聊天记录" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
                [[NSNotificationCenter defaultCenter] postNotificationName:@"ClearCurrentHistory" object:nil];
                [DBTool clearHistoryWithSender_id:UserEntity.sharedUser.user_id receiver_id:self.receiver_id];
            }]];
            [vc addAction:[UIAlertAction actionWithTitle:@"取消" style:(UIAlertActionStyleCancel) handler:nil]];
            [self presentViewController:vc animated:YES completion:nil];
        }
    }
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

@end
