//
//  BulletinListController.m
//  Folder
//
//  Created by chen on 2022/4/18.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "BulletinListController.h"
#import "HttpClient.h"
#import "BulletinListCell.h"


@interface BulletinListController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, strong) NSMutableArray *dataArray;

@end

@implementation BulletinListController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"BulletinListCell" bundle:nil] forCellReuseIdentifier:@"BulletinListCell"];
    [self fetch_data];
}

-(void)fetch_data{
    
    [HttpClient GET:@"shop/bulletin_list" parameters:@{@"cursor_id":@"0"} success:^(id  _Nonnull json) {
        
        NSArray *data = json[@"data"];
        [self.dataArray addObjectsFromArray:data];
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.dataArray.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = self.dataArray[indexPath.row];
    
    BulletinListCell *cell = [tableView dequeueReusableCellWithIdentifier:@"BulletinListCell"];
    
    
    return cell;
}

-(NSMutableArray *)dataArray{
    if (_dataArray == nil) {
        _dataArray = [NSMutableArray new];
    }
    return _dataArray;
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}
@end
