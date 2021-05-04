//
//  ConfirmOrderController.m
//  Folder
//
//  Created by chen on 2021/4/27.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "ConfirmOrderController.h"
#import "DefaultAddressCell.h"
#import "HttpClient.h"
#import "AddressListController.h"
#import "ConfirmOrderGoodsCell.h"
#import "CartSectionHeaderView.h"
#import "ShopViewController.h"
#import "ImagesDetailController.h"


@interface ConfirmOrderController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UILabel *total_label;

@property (strong, nonatomic) NSDictionary *data_dic;
@property (assign, nonatomic) NSInteger pay_way_index;
@end

@implementation ConfirmOrderController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"DefaultAddressCell" bundle:nil] forCellReuseIdentifier:@"DefaultAddressCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"ConfirmOrderGoodsCell" bundle:nil] forCellReuseIdentifier:@"ConfirmOrderGoodsCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"CartSectionHeaderView" bundle:nil] forHeaderFooterViewReuseIdentifier:@"CartSectionHeaderView"];
    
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
    if (self.data_dic == nil) {
        return 0;
    }
    NSArray *section_data_array = self.data_dic[@"section_data_list"];
    return  section_data_array.count + 1;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    if (section == 0) {
        
        return 1;
    }else if (section == [tableView numberOfSections] - 1){ //pay way
    
        return 2;
    }else{
        
        NSArray *section_data_array = self.data_dic[@"section_data_list"];

        NSDictionary *cart_dic = section_data_array[section];
        NSArray *shop_goods_list = cart_dic[@"shop_goods_list"];
        
        return shop_goods_list.count;
    }
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    
    if (section == 0 || section == [tableView numberOfSections] - 1) {
        return 0.01;
    }
    return 6 + 26 + 6;
}

-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{
    
    if (section == 0 || section == [tableView numberOfSections] - 1) {
        return nil;
    }
    NSArray *section_data_array = self.data_dic[@"section_data_list"];

    NSDictionary *section_dic = section_data_array[section];
    
    CartSectionHeaderView *view = [tableView dequeueReusableHeaderFooterViewWithIdentifier:@"CartSectionHeaderView"];
    
    [view fill_view:section_dic[@"shop"]];
    
    view.shop_btn.tag = section;
    [view.shop_btn addTarget:self action:@selector(to_shop_vc:) forControlEvents:(UIControlEventTouchUpInside)];
    
    return view;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        
        DefaultAddressCell *cell = [tableView dequeueReusableCellWithIdentifier:@"DefaultAddressCell"];
        
        NSArray *section_data_array = self.data_dic[@"section_data_list"];
        
        NSDictionary *default_address = section_data_array[indexPath.section];
        
        [cell fill_view:default_address[@"default_address"]];
        
        return cell;
    }else if (indexPath.section == [tableView numberOfSections] - 1){
        
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"UITableViewCell"];
        
        if (cell == nil) {
            cell = [[UITableViewCell alloc]initWithStyle:(UITableViewCellStyleDefault) reuseIdentifier:@"UITableViewCell"];
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
        }
        
        if (indexPath.row == 0) {
            
            cell.imageView.image = [UIImage imageNamed:@"pay_wechat_22"];
            cell.textLabel.text = @"微信";
            
        }else if (indexPath.row == 1) {
            
            cell.imageView.image = [UIImage imageNamed:@"pay_alipay_22"];
            cell.textLabel.text = @"支付宝";
        }else{
            cell.imageView.image = [UIImage imageNamed:@"pay_alipay_22"];
            cell.textLabel.text = @"云闪付";
        }
        
        if (self.pay_way_index == indexPath.row) {
             
            cell.accessoryType = UITableViewCellAccessoryCheckmark;
        }else{
            cell.accessoryType = UITableViewCellAccessoryNone;
        }
        
        return cell;
    }else {
        
        NSArray *section_data_array = self.data_dic[@"section_data_list"];
        
        NSDictionary *cart_dic = section_data_array[indexPath.section];
        NSArray *shop_goods_list = cart_dic[@"shop_goods_list"];
        
        NSDictionary *goods_dic = shop_goods_list[indexPath.row];
        
        ConfirmOrderGoodsCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ConfirmOrderGoodsCell"];
        
        [cell fill_view:goods_dic];

        return cell;
    }
    return nil;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.section == 0) {
        AddressListController *vc = [[AddressListController alloc]init];
        
        vc.selectBlock = ^(NSDictionary * _Nonnull addressDic) {
    
        };
        [self.navigationController pushViewController:vc animated:YES];
    }else if (indexPath.section == [tableView numberOfSections] - 1){
        
        self.pay_way_index = indexPath.row;
        [self.tableview reloadData];
        
    }else{
        NSArray *section_data_array = self.data_dic[@"section_data_list"];
        
        NSDictionary *section_dic = section_data_array[indexPath.section];
        NSArray *shop_goods_list = section_dic[@"shop_goods_list"];
        
        NSDictionary *cart_dic = shop_goods_list[indexPath.row];
        
        ImagesDetailController *vc = [[ImagesDetailController alloc]init];
        vc.goods_id = cart_dic[@"goods_id"];
        [self.navigationController pushViewController:vc animated:YES];
    }
}

-(void)to_shop_vc:(UIButton *)sender{
    
    NSArray *section_data_array = self.data_dic[@"section_data_list"];
    NSDictionary *section_dic = section_data_array[sender.tag];
    
    ShopViewController *vc = [[ShopViewController alloc]init];
    vc.shop_id = section_dic[@"shop_id"];
    
    [self.navigationController pushViewController:vc animated:YES];
}

- (IBAction)submitOrder:(id)sender {
    
    // cart_id_list  address_id  pay_way
    [HttpClient POST:@"order/create_order" parameters:@{} success:^(id  _Nonnull json) {
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
@end
