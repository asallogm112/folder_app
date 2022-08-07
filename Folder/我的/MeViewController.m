//
//  MeViewController.m
//  Nearby
//
//  Created by chen on 2020/3/16.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "MeViewController.h"
#import "MeHeaderCell.h"
#import "MeImageTextCell.h"
#import "OkHttp.h"
#import "FollowingListController.h"
#import "FansListController.h"
#import "UserEntity.h"
#import "ShoppingCartController.h"
#import "AddressListController.h"
#import "ShoppingCartController.h"
#import "MyOrderListController.h"
#import "ChatViewController.h"
#import "CreateShopController.h"
#import "UserPageController.h"
#import "GoodsCollectionController.h"
#import "DarkModeController.h"
#import "ReportFeedbackController.h"
#import "MyLikeViewController.h"
#import "ShopManageController.h"
#import "ShopCreateProgressController.h"
#import "OpenLiveStreamController.h"
#import "WatchLiveStreamController.h"
#import "OpenLiveStreamController_v2.h"

@interface MeViewController ()<UITableViewDataSource,UITableViewDelegate>
    
@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (nonatomic, strong) NSDictionary *data_dic;

@end

@implementation MeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
     
    //vid: v0300fg10000c2jl51j2ksv5v9sg3tfg
    //video_cover_uri: tos-cn-p-0015/cf9d10130a304b60a625d872f9ccde41
    //https://p29.douyinpic.com/img/tos-cn-p-0015/cf9d10130a304b60a625d872f9ccde41~c5_300x400.jpeg?from=4257465056_large
//    @"https://realsee.com/lianjia/vdrj5DR6qdXDq8Oe/kRmPjrQJyQoAIAIMhATnO6DHDJ9xnKB7/?isnewimsdk=100"; //gallery
    
//    vr = @"https://vr.realsee.cn/vr/K8xbMyPd8b73A62d/k8GnqRzSOhBx9rYyEyy2saF4yAlZfbLV/"; //realsee: door
    
    [self.tableview registerNib:[UINib nibWithNibName:@"MeHeaderCell" bundle:nil] forCellReuseIdentifier:@"MeHeaderCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"MeImageTextCell" bundle:nil] forCellReuseIdentifier:@"MeImageTextCell"];
    
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    [self fetch_data];
}

-(void)fetch_data{
    [OkHttp GET:@"me/user_center" parameters:@{} success:^(id  _Nonnull json) {
        
        self.data_dic = json[@"data"];
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 0.1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    return 8;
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
    
    int count = ceilf(section_items.count / 4.0);
    
    return count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        
        MeHeaderCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MeHeaderCell"];
        
        NSArray *section_list = self.data_dic[@"section_list"];
        NSDictionary *dic = section_list[indexPath.section]; //user data map
        
        [cell fill_view:dic];
        
        [cell.btn_1 addTarget:self action:@selector(pushToMomentVC:) forControlEvents:(UIControlEventTouchUpInside)];
        [cell.btn_2 addTarget:self action:@selector(pushToFollowingVC:) forControlEvents:(UIControlEventTouchUpInside)];
        [cell.btn_3 addTarget:self action:@selector(pushToFansVC:) forControlEvents:(UIControlEventTouchUpInside)];
        
        return cell;
        
    }else {
        
        MeImageTextCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MeImageTextCell"];
        
        NSArray *section_list = self.data_dic[@"section_list"];
        
        NSArray *section_items = section_list[indexPath.section];
        
        NSInteger index = indexPath.row * 4 ;
        
        cell.btn_1.tag = index + 0 + 100 * indexPath.section;
        cell.btn_2.tag = index + 1 + 100 * indexPath.section;
        cell.btn_3.tag = index + 2 + 100 * indexPath.section;
        cell.btn_4.tag = index + 3 + 100 * indexPath.section;
        
        [cell.btn_1 addTarget:self action:@selector(itemDidClicked:) forControlEvents:(UIControlEventTouchUpInside)];
        [cell.btn_2 addTarget:self action:@selector(itemDidClicked:) forControlEvents:(UIControlEventTouchUpInside)];
        [cell.btn_3 addTarget:self action:@selector(itemDidClicked:) forControlEvents:(UIControlEventTouchUpInside)];
        [cell.btn_4 addTarget:self action:@selector(itemDidClicked:) forControlEvents:(UIControlEventTouchUpInside)];
        
        if (index + 0 < section_items.count) {
            
            NSDictionary *dic = section_items[index];
            cell.icon_1.image = [UIImage imageNamed:dic[@"image"]];
            cell.label_1.text = dic[@"title"];
        }
        if (index + 1 < section_items.count) {
            
            NSDictionary *dic = section_items[index + 1];
            cell.icon_2.image = [UIImage imageNamed:dic[@"image"]];
            cell.label_2.text = dic[@"title"];
        }
        if (index + 2 < section_items.count) {
            
            NSDictionary *dic = section_items[index + 2];
            cell.icon_3.image = [UIImage imageNamed:dic[@"image"]];
            cell.label_3.text = dic[@"title"];
        }
        if (index + 3 < section_items.count) {
            
            NSDictionary *dic = section_items[index + 3];
            cell.icon_4.image = [UIImage imageNamed:dic[@"image"]];
            cell.label_4.text = dic[@"title"];
        }
        
        return cell;
        
    }
    
    return [UITableViewCell new];
}

-(void)pushToMomentVC:(UIButton *)sender{
    
    UserPageController *vc = [[UserPageController alloc]init];
    vc.user_id = UserEntity.sharedUser.user_id;
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)pushToFollowingVC:(UIButton *)sender{
    
    FollowingListController *vc = [[FollowingListController alloc]init];
    vc.following_id = UserEntity.sharedUser.user_id;
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)pushToFansVC:(UIButton *)sender{
    
    FansListController *vc = [[FansListController alloc]init];
    vc.following_id = UserEntity.sharedUser.user_id;
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)itemDidClicked:(UIButton *)sender{
    
    NSInteger tag = sender.tag;
    
    NSInteger section = tag / 100;
    NSInteger row = tag % 100;
    
    NSArray *section_list = self.data_dic[@"section_list"];
    if (section >= section_list.count) {
        return;
    }
    
    NSArray *section_items = section_list[section];
    if (row >= section_items.count) {
        return;
    }
    
    NSDictionary *dic = section_items[row];
    
    NSString *title = dic[@"title"];
    
    if ([title containsString:@"购物车"]) {
//        ShoppingCartController *vc = [[ShoppingCartController alloc]init];
        OpenLiveStreamController *vc = [[OpenLiveStreamController alloc]init];
        
        [self.navigationController pushViewController:vc animated:YES];
        
    }else if ([title containsString:@"我的订单"]) {
        
        WatchLiveStreamController *vc = [[WatchLiveStreamController alloc]init];
        
        [self.navigationController pushViewController:vc animated:YES];
        
    }else if ([title containsString:@"地址"]) {
        
//        AddressListController *vc = [[AddressListController alloc]init];
//
//        [self.navigationController pushViewController:vc animated:YES];
        
        OpenLiveStreamController_v2 *vc = [[OpenLiveStreamController_v2 alloc]init];
        vc.host = @"rtmp://192.168.0.101";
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


- (IBAction)do_setting:(id)sender {
//    NSString *path = [[NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) objectAtIndex:0] stringByAppendingPathComponent:@"User.archive"];
//    [NSKeyedArchiver archiveRootObject:NULL toFile:path];
}

@end
