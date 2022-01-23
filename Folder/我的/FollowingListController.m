//
//  FollowingListController.m
//  Folder
//
//  Created by chen on 2021/4/17.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "FollowingListController.h"
#import "HttpClient.h"
#import "FollowingListCell.h"
#import "ShopViewController.h"
#import "ShopTabController.h"

@interface FollowingListController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UILabel *title_label;

@property (nonatomic, strong) NSMutableArray *dataArray;
@end

@implementation FollowingListController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"FollowingListCell" bundle:nil] forCellReuseIdentifier:@"FollowingListCell"];
    
    [self fetch_data];
}

-(void)fetch_data{
    
    NSMutableDictionary *params = @{}.mutableCopy;
    [params setValue:self.following_id forKey:@"following_id"];
    
    [HttpClient GET:@"user/following_list" parameters:params success:^(id  _Nonnull json) {
         
        NSArray *data = json[@"data"];
        [self.dataArray addObjectsFromArray:data];
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    return _dataArray.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = _dataArray[indexPath.row];

    FollowingListCell *cell = [tableView dequeueReusableCellWithIdentifier:@"FollowingListCell"];
    
    [cell fill_view:dic];
    
    cell.follow_btn.tag = indexPath.row;
    [cell.follow_btn addTarget:self action:@selector(follow_user:) forControlEvents:(UIControlEventTouchUpInside)];
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = _dataArray[indexPath.row];
    
    if ([dic[@"gender"] intValue] >= 2) {
        ShopTabController *vc = [[ShopTabController alloc]init];
        
        vc.shop_id = dic[@"following_id"];
        [self.navigationController pushViewController:vc animated:YES];
    }
}

-(void)follow_user:(UIButton *)sender{
    
    NSDictionary *dic = _dataArray[sender.tag];
    
    sender.enabled = NO;
    [HttpClient POST:@"user/follow_or_unfollow" parameters:dic success:^(id  _Nonnull json) {
        
        sender.enabled = YES;
        
        NSMutableDictionary *mdic = dic.mutableCopy;
        mdic[@"following_status"] = [NSString stringWithFormat:@"%@",json[@"data"]];
        
        [self.dataArray replaceObjectAtIndex:sender.tag withObject:mdic];
        
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
        sender.enabled = YES;
    }];
}

-(NSMutableArray *)dataArray{
    if (_dataArray == nil) {
        _dataArray = [NSMutableArray new];
    }
    return _dataArray;
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

@end
