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
    
    [HttpClient GET:@"user/following_list" parameters:@{@"whose_id":self.whose_id} success:^(id  _Nonnull json) {
         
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
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = _dataArray[indexPath.row];
    
    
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
