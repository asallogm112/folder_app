//
//  ExpressAddressController.m
//  Folder
//
//  Created by chen on 2021/4/22.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "ExpressAddressController.h"
#import "HttpClient.h"
#import "ExpressAddressCell.h"
#import "NewAddressController.h"

@interface ExpressAddressController ()<UITableViewDataSource>

@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, strong) NSArray *dataArray;
@end

@implementation ExpressAddressController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"ExpressAddressCell" bundle:nil] forCellReuseIdentifier:@"ExpressAddressCell"];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    [self fetch_data];
}

-(void)fetch_data{
    [HttpClient GET:@"user/express_address_list" parameters:@{} success:^(id  _Nonnull json) {
        
        self.dataArray = json[@"data"];
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return _dataArray.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = _dataArray[indexPath.row];
    
    ExpressAddressCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ExpressAddressCell"];
    
    [cell fill_view:dic];
    
    cell.edit_btn.tag = indexPath.row;
    [cell.edit_btn addTarget:self action:@selector(edit_address:) forControlEvents:(UIControlEventTouchUpInside)];
    
    return cell;
}

- (void)edit_address:(UIButton *)sender {
    NSDictionary *dic = _dataArray[sender.tag];

    NewAddressController *vc = [[NewAddressController alloc]init];
    vc.address_id = dic[@"address_id"];
    [self.navigationController pushViewController:vc animated:YES];
}

- (IBAction)newAddress:(id)sender {
    NewAddressController *vc = [[NewAddressController alloc]init];
    [self.navigationController pushViewController:vc animated:YES];
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

@end
