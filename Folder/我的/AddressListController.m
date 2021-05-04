//
//  AddressListController.m
//  Folder
//
//  Created by chen on 2021/4/22.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "AddressListController.h"
#import "HttpClient.h"
#import "AddressListCell.h"
#import "NewAddressController.h"

@interface AddressListController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, strong) NSArray *dataArray;
@end

@implementation AddressListController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"AddressListCell" bundle:nil] forCellReuseIdentifier:@"AddressListCell"];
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
    
    AddressListCell *cell = [tableView dequeueReusableCellWithIdentifier:@"AddressListCell"];
    
    [cell fill_view:dic];
    
    cell.edit_btn.tag = indexPath.row;
    [cell.edit_btn addTarget:self action:@selector(edit_address:) forControlEvents:(UIControlEventTouchUpInside)];
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    if (self.selectBlock) {
        NSDictionary *dic = _dataArray[indexPath.row];
        self.selectBlock(dic);
        [self.navigationController popViewControllerAnimated:YES];
    }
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
