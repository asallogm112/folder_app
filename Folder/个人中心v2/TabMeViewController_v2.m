//
//  TabMeViewController_v2.m
//  Folder
//
//  Created by chen on 2022/6/30.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "TabMeViewController_v2.h"
#import "MeHeaderCell_v2.h"
#import "ImageLabelArrowCell.h"
#import "OkHttp.h"
#import "ShoppingCartController.h"
#import "ChatViewController.h"
#import "AddressListController.h"
#import "ShopManageController.h"
#import "GoodsCollectionController.h"
#import "DarkModeController.h"
#import "ReportFeedbackController.h"
#import "MyLikeViewController.h"
#import "ShopCreateProgressController.h"
#import "MyOrderListController.h"
#import "UserEntity.h"

@interface TabMeViewController_v2 ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, strong) NSDictionary *data_dic;

@end

@implementation TabMeViewController_v2

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"MeHeaderCell_v2" bundle:nil] forCellReuseIdentifier:@"MeHeaderCell_v2"];
    [self.tableview registerNib:[UINib nibWithNibName:@"ImageLabelArrowCell" bundle:nil] forCellReuseIdentifier:@"ImageLabelArrowCell"];
 
    self.tableview.estimatedRowHeight = 150;
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self fetch_data];
}

-(void)fetch_data{
    [OkHttp GET:@"me/user_center" parameters:@{} success:^(id  _Nonnull json) {
        
        self.data_dic = json[@"data"];
        [self.tableview reloadData];
        
    } failure:^(id _Nonnull error) {
        
    }];
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 0.1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    return 10;
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    
    if (self.data_dic == nil) {
        
        return 0;
    }

    NSArray *section_list = self.data_dic[@"section_list"];
    return section_list.count;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if (section == 0) { //header
        return 1;
    }
    NSArray *section_list = self.data_dic[@"section_list"];
    
    NSArray *section_items = section_list[section];
    
    return section_items.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSArray *section_list = self.data_dic[@"section_list"];

    if (indexPath.section == 0) {
        
        MeHeaderCell_v2 *cell = [tableView dequeueReusableCellWithIdentifier:@"MeHeaderCell_v2"];
        
        NSDictionary *dic = section_list[indexPath.section]; //user data map

        [cell fill_view:dic];
        
        return cell;
    }else {
        ImageLabelArrowCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ImageLabelArrowCell"];
        
        NSArray *section_items = section_list[indexPath.section];
        NSDictionary *dic = section_items[indexPath.row];
        
        cell.title_label.text = dic[@"title"];
        cell.icon_image.image = [UIImage imageNamed:dic[@"image"]];
        
        return cell;
    }
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSArray *section_list = self.data_dic[@"section_list"];
    
    NSArray *section_items = section_list[indexPath.section];
    
    NSDictionary *dic = section_items[indexPath.row];
    
    NSString *title = dic[@"title"];
    
    if ([title containsString:@"购物车"]) {
        ShoppingCartController *vc = [[ShoppingCartController alloc]init];
        
        [self.navigationController pushViewController:vc animated:YES];
        
    }else if ([title containsString:@"我的订单"]) {
        
        MyOrderListController *vc = [[MyOrderListController alloc]init];
        [self.navigationController pushViewController:vc animated:YES];
        
    }else if ([title containsString:@"地址"]) {
        
        AddressListController *vc = [[AddressListController alloc]init];

        [self.navigationController pushViewController:vc animated:YES];
        
    }else if ([title containsString:@"客服"]) {
        
        NSDictionary *chat_info = dic[@"chat_info"];
        
        ChatViewController *vc = [[ChatViewController alloc]init];
        vc.receiver_id = chat_info[@"receiver_id"];
        vc.receiver_name = chat_info[@"receiver_name"];
        vc.receiver_avatar = chat_info[@"receiver_avatar"];
        [self.navigationController pushViewController:vc animated:YES];
        
    }else if ([title containsString:@"我的店铺"]) {
        
        ShopManageController *vc = [[ShopManageController alloc]init];
        [self.navigationController pushViewController:vc animated:YES];
        
    }else if ([title containsString:@"商品收藏"]) {
        
        GoodsCollectionController *vc = [[GoodsCollectionController alloc]init];
        [self.navigationController pushViewController:vc animated:YES];
        
    }else if ([title containsString:@"模式"]) {
        
        DarkModeController *vc = [[DarkModeController alloc]init];
        [self.navigationController pushViewController:vc animated:YES];
        
    }else if ([title containsString:@"意见反馈"]) {
        
        ReportFeedbackController *vc = [[ReportFeedbackController alloc]init];
        [self.navigationController pushViewController:vc animated:YES];
        
    }else if ([title containsString:@"喜欢"]) {
        MyLikeViewController *vc = [[MyLikeViewController alloc]init];
        [self.navigationController pushViewController:vc animated:YES];
    }
    else if ([title containsString:@"创建店铺"]) {
        ShopCreateProgressController *vc = [[ShopCreateProgressController alloc]init];
        
        [self.navigationController pushViewController:vc animated:YES];
    }
}

- (IBAction)doLogout:(id)sender {
    
    UIAlertController *vc = [UIAlertController alertControllerWithTitle:@"确定退出登录吗" message:@"" preferredStyle:(UIAlertControllerStyleAlert)];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"取消" style:(UIAlertActionStyleCancel) handler:nil]];
    [vc addAction:[UIAlertAction actionWithTitle:@"确定" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
        
        UITabBarController *tabVC = (id)self.parentViewController;
        
        [tabVC.delegate tabBarController:tabVC didSelectViewController:tabVC.viewControllers.firstObject];
        [tabVC setSelectedIndex:0];
        [UserEntity logOut];
    }]];
    [self presentViewController:vc animated:YES completion:nil];
}
@end
