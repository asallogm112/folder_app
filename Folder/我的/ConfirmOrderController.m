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
#import "ImageTextTableCell.h"
#import "ShopTabController.h"


@interface ConfirmOrderController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UILabel *total_label;

@property (assign, nonatomic) NSInteger pay_way_index;

@property (strong, nonatomic) NSDictionary *address_dic;
@end

@implementation ConfirmOrderController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"DefaultAddressCell" bundle:nil] forCellReuseIdentifier:@"DefaultAddressCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"ConfirmOrderGoodsCell" bundle:nil] forCellReuseIdentifier:@"ConfirmOrderGoodsCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"ImageTextTableCell" bundle:nil] forCellReuseIdentifier:@"ImageTextTableCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"CartSectionHeaderView" bundle:nil] forHeaderFooterViewReuseIdentifier:@"CartSectionHeaderView"];
    
}

-(void)setData_dic:(NSDictionary *)data_dic{
    
    _data_dic = data_dic;
    
    NSArray *section_data_list = self.data_dic[@"section_data_list"];
    if (section_data_list.count == 0) {
        return;
    }
    NSDictionary *address_dic = section_data_list[0];
    self.address_dic = address_dic[@"default_address"];
    
    [self.tableview reloadData];
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    if (self.data_dic == nil) {
        return 0;
    }
    NSArray *section_data_list = self.data_dic[@"section_data_list"];
    return  section_data_list.count + 1; // +1 支付方式
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    if (section == 0) {
        
        return 1;
    }else if (section == [tableView numberOfSections] - 1){ //pay way
    
        return 2;
    }else{
        
        NSArray *section_data_list = self.data_dic[@"section_data_list"];

        NSDictionary *cart_dic = section_data_list[section];
        NSArray *shop_goods_list = cart_dic[@"shop_goods_list"];
        
        return shop_goods_list.count;
    }
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    
    if (section == 0 || section == [tableView numberOfSections] - 1) {
        return 0.01;
    }
    return 12 + 26 + 12;
}

-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{
    
    if (section == 0 || section == [tableView numberOfSections] - 1) {
        return nil;
    }
    NSArray *section_data_list = self.data_dic[@"section_data_list"];

    NSDictionary *section_dic = section_data_list[section];
    
    CartSectionHeaderView *view = [tableView dequeueReusableHeaderFooterViewWithIdentifier:@"CartSectionHeaderView"];
    
    [view fill_view:section_dic[@"shop"]];
    
    view.shop_btn.tag = section;
    [view.shop_btn addTarget:self action:@selector(to_shop_vc:) forControlEvents:(UIControlEventTouchUpInside)];
    
    return view;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        
        DefaultAddressCell *cell = [tableView dequeueReusableCellWithIdentifier:@"DefaultAddressCell"];
        
        [cell fill_view:self.address_dic];
        
        return cell;
    }else if (indexPath.section == [tableView numberOfSections] - 1){
        
        ImageTextTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ImageTextTableCell"];
        
        if (indexPath.row == 0) {
            
            cell.image_icon.image = [UIImage imageNamed:@"pay_wechat_22"];
            cell.title_label.text = @"微信";
            
        }else if (indexPath.row == 1) {
            
            cell.image_icon.image = [UIImage imageNamed:@"pay_alipay_22"];
            cell.title_label.text = @"支付宝";
        }else{
            cell.image_icon.image = [UIImage imageNamed:@"pay_alipay_22"];
            cell.title_label.text = @"云闪付";
        }
        
        if (self.pay_way_index == indexPath.row) {
             
            cell.accessoryType = UITableViewCellAccessoryCheckmark;
        }else{
            cell.accessoryType = UITableViewCellAccessoryNone;
        }
        
        return cell;
    }else {
        
        NSArray *section_data_list = self.data_dic[@"section_data_list"];
        
        NSDictionary *cart_dic = section_data_list[indexPath.section];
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
            
            self.address_dic = addressDic;
            [self.tableview reloadData];
        };
        [self.navigationController pushViewController:vc animated:YES];
        
    }else if (indexPath.section == [tableView numberOfSections] - 1){
        
        self.pay_way_index = indexPath.row;
        [self.tableview reloadData];
        
    }else{
        NSArray *section_data_list = self.data_dic[@"section_data_list"];
        
        NSDictionary *section_shop_dic = section_data_list[indexPath.section];
        NSArray *shop_goods_list = section_shop_dic[@"shop_goods_list"];
        
        NSDictionary *cart_dic = shop_goods_list[indexPath.row];
        
        ImagesDetailController *vc = [[ImagesDetailController alloc]init];
        vc.goods_id = cart_dic[@"goods_id"];
        [self.navigationController pushViewController:vc animated:YES];
    }
}

-(void)to_shop_vc:(UIButton *)sender{
    
    NSArray *section_data_list = self.data_dic[@"section_data_list"];
    NSDictionary *section_shop_dic = section_data_list[sender.tag];
    
    ShopTabController *vc = [[ShopTabController alloc]init];
    vc.shop_id = section_shop_dic[@"shop_id"];
    
    [self.navigationController pushViewController:vc animated:YES];
}

//https://ken.snssdk.com/order/buyRender?b_type_new=2&b_type_new=2&version_code=15.7.0&js_sdk_version=2.6.0.7&tma_jssdk_version=2.6.0.7&app_name=aweme&app_version=15.7.0&vid=AC953577-CF2F-43F6-BB23-83B6D2803509&device_id=1776430555603863&channel=App%20Store&slide_guide_has_shown=1&mcc_mnc=&aid=1128&minor_status=0&screen_width=750&openudid=1ac4877ffdb8e12be52e6c4d29d7113c5610ff83&cdid=347FFB20-248F-4651-A97B-EFDF4EB61D90&os_api=18&ac=WIFI&os_version=13.5.1&appTheme=dark&device_platform=iphone&build_number=157011&is_vcd=1&device_type=iPhone9,1&iid=1724486799866972&idfa=B7F18EEE-6D2A-4C2B-A0E6-A3C64B62D52D
- (IBAction)submitOrder:(id)sender {
    
    // cart_id_list count  address_id  pay_way
    NSArray *section_data_list = self.data_dic[@"section_data_list"];

    NSMutableArray *order_list = @[].mutableCopy;
    
    for (NSDictionary *section_shop_dic in section_data_list) {
        
        if (section_shop_dic[@"shop"] == nil || section_shop_dic[@"shop_goods_list"] == nil) {
            continue;
        }
        
        NSMutableDictionary *order = @{}.mutableCopy;
        [order_list addObject:order];
        
        [order setValue:section_shop_dic[@"shop"][@"shop_id"] forKey:@"shop_id"];
        [order setValue:section_shop_dic[@"shop"][@"shop_name"] forKey:@"shop_name"];
        [order setValue:section_shop_dic[@"shop"][@"avatar_url"] forKey:@"avatar_url"];
        [order setValue:self.address_dic[@"address_id"] forKey:@"address_id"];
        
        NSMutableArray *order_goods_list = @[].mutableCopy;
        [order setValue:order_goods_list forKey:@"order_goods_list"];
        
        NSArray *shop_goods_list = section_shop_dic[@"shop_goods_list"];
        
        for (NSDictionary *cart_dic in shop_goods_list) {
            
            NSMutableDictionary *order_goods = @{}.mutableCopy;
            [order_goods setValue:cart_dic[@"user_id"] forKey:@"user_id"];
            [order_goods setValue:cart_dic[@"goods_id"] forKey:@"goods_id"];
            [order_goods setValue:cart_dic[@"shop_id"] forKey:@"shop_id"];
            [order_goods setValue:cart_dic[@"count"] forKey:@"count"];
            [order_goods setValue:cart_dic[@"sku_combine"] forKey:@"sku_combine"];
            [order_goods setValue:cart_dic[@"add_price"] forKey:@"add_price"];
            [order_goods setValue:cart_dic[@"sku_price_id"] forKey:@"sku_price_id"];
            [order_goods setValue:cart_dic[@"unit"] forKey:@"unit"];
            [order_goods setValue:self.address_dic[@"address_id"] forKey:@"address_id"];
            
            [order_goods_list addObject:order_goods];
        }
    }
    
    [HttpClient POST:@"order/create_order" parameters:@{@"body":order_list} success:^(id  _Nonnull json) {
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
@end
