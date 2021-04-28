//
//  ConfirmOrderController.m
//  Folder
//
//  Created by chen on 2021/4/27.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "ConfirmOrderController.h"
#import "ExpressAddressCell.h"
#import "HttpClient.h"

@interface ConfirmOrderController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UILabel *total_label;

@property (strong, nonatomic) NSDictionary *data_dic;

@end

@implementation ConfirmOrderController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"ExpressAddressCell" bundle:nil] forCellReuseIdentifier:@"ExpressAddressCell"];
//    [self.tableview registerNib:[UINib nibWithNibName:@"" bundle:nil] forCellReuseIdentifier:@""];
//
//    [self.tableview registerNib:[UINib nibWithNibName:@"" bundle:nil] forCellReuseIdentifier:@""];
//    [self.tableview registerNib:[UINib nibWithNibName:@"" bundle:nil] forCellReuseIdentifier:@""];
    
    [self fetch_data];
}

-(void)fetch_data{
    
    [HttpClient GET:@"order/confirm_order" parameters:@{@"cart_id_list":[self.cart_id_array componentsJoinedByString:@","]} success:^(id  _Nonnull json) {
        
        self.data_dic = json[@"data"];
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 1;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    if (section == 0) {
        return 1;
    }else if (section == [tableView numberOfSections] - 1){
        
        return 1;
    }else{
        
//        NSDictionary *cart_dic = _section_data_array[section];
//        NSArray *shop_goods_list = cart_dic[@"shop_goods_list"];
        
//        return shop_goods_list.count;
        return 1;
    }
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        
        ExpressAddressCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ExpressAddressCell"];
        
        [cell fill_view:self.data_dic[@"default_address"]];
        
        return cell;
    }
    return nil;
}

- (IBAction)submitOrder:(id)sender {
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
@end
