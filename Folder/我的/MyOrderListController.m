//
//  MyOrderListController.m
//  Folder
//
//  Created by chen on 2021/4/22.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "MyOrderListController.h"
#import "HttpClient.h"
#import "ConfirmOrderGoodsCell.h"
#import "CartSectionHeaderView.h"
#import "ShopViewController.h"
#import "OrderSectionFooterView.h"
#import "ImagesDetailController.h"
#import "VideoDetailController.h"
#import "GoodsDetailController.h"
#import "ShopTabController.h"
#import "ShopTabController.h"


@interface MyOrderListController ()<UITableViewDataSource,UITableViewDelegate>
@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, strong) NSMutableArray *dataArray;

@end

@implementation MyOrderListController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"ConfirmOrderGoodsCell" bundle:nil] forCellReuseIdentifier:@"ConfirmOrderGoodsCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"CartSectionHeaderView" bundle:nil] forHeaderFooterViewReuseIdentifier:@"CartSectionHeaderView"];
    [self.tableview registerNib:[UINib nibWithNibName:@"OrderSectionFooterView" bundle:nil] forHeaderFooterViewReuseIdentifier:@"OrderSectionFooterView"];
    
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    [self fetch_data];
}

-(void)fetch_data{
    
    [HttpClient GET:@"order/order_list" parameters:@{} success:^(id  _Nonnull json) {
        
        [self.dataArray removeAllObjects]; //todo 分页时候,要做处理
        
        NSArray *data = json[@"data"];
        [self.dataArray addObjectsFromArray:data];
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
            
    }];
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return self.dataArray.count;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    NSDictionary *order_dic = self.dataArray[section];
    
    NSArray *order_goods_list = order_dic[@"order_goods_list"];
    
    return order_goods_list.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    
    return 12 + 26 + 12;
}

-(CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    
    NSDictionary *section_dic = _dataArray[section];
    NSArray *btn_list = section_dic[@"btn_list"];
    
    if (btn_list.count > 0) {
        return 15 + 24 + 15 + 30 + 15 + 12; //section_padding : 12
    }
    return 15 + 24 + 15 + 12;
}

-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{
    
    NSDictionary *section_dic = _dataArray[section];
    
    CartSectionHeaderView *view = [tableView dequeueReusableHeaderFooterViewWithIdentifier:@"CartSectionHeaderView"];
    
    [view fill_view:section_dic];
    
    view.shop_btn.tag = section;
    [view.shop_btn addTarget:self action:@selector(to_shop_vc:) forControlEvents:(UIControlEventTouchUpInside)];
    
    return view;
}

-(UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section{
    
    NSDictionary *section_dic = _dataArray[section];
    
    OrderSectionFooterView *view = [tableView dequeueReusableHeaderFooterViewWithIdentifier:@"OrderSectionFooterView"];
    
    [view fill_view:section_dic];
    
    view.btn_1.tag = section * 100 + 0;
    view.btn_2.tag = section * 100 + 1;
    view.btn_3.tag = section * 100 + 2;
    
    [view.btn_1 addTarget:self action:@selector(order_btn_clicked:) forControlEvents:(UIControlEventTouchUpInside)];
    [view.btn_2 addTarget:self action:@selector(order_btn_clicked:) forControlEvents:(UIControlEventTouchUpInside)];
    [view.btn_3 addTarget:self action:@selector(order_btn_clicked:) forControlEvents:(UIControlEventTouchUpInside)];

    return view;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *order_dic = _dataArray[indexPath.section];
    NSArray *order_goods_list = order_dic[@"order_goods_list"];
    
    NSDictionary *goods_dic = order_goods_list[indexPath.row];
    
    ConfirmOrderGoodsCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ConfirmOrderGoodsCell"];
    
    [cell fill_view:goods_dic];
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
 
    NSDictionary *order_dic = _dataArray[indexPath.section];
    NSArray *order_goods_list = order_dic[@"order_goods_list"];
    
    NSDictionary *goods_dic = order_goods_list[indexPath.row];
    
    int detail_vc_type = [goods_dic[@"detail_vc_type"] intValue];
    
    if (detail_vc_type == 0) { //images
        
        ImagesDetailController *vc = [[ImagesDetailController alloc]init];
        vc.goods_id = goods_dic[@"goods_id"];
        [self.navigationController pushViewController:vc animated:YES];
        
    }else if (detail_vc_type == 1) { //video
    
        VideoDetailController *vc = [[VideoDetailController alloc]init];
        vc.goods_id = goods_dic[@"goods_id"];
        [self.navigationController pushViewController:vc animated:YES];
        
    }else if (detail_vc_type == 2) { //traditional
        
        GoodsDetailController *vc = [[GoodsDetailController alloc]init];
        vc.goods_id = goods_dic[@"goods_id"];
        [self.navigationController pushViewController:vc animated:YES];
    }
}

-(void)order_btn_clicked:(UIButton *)sender{
    
    NSInteger tag = sender.tag;
    
    NSInteger section = tag / 100;
    NSInteger row = tag % 100;
    
    NSDictionary *order_dic = _dataArray[section];
    NSArray *btn_list = order_dic[@"btn_list"];
    
    NSDictionary *btn_dic = btn_list[row];
    
    NSString *title = btn_dic[@"text"];
    
    if ([title containsString:@"确认收货"]) {
        
    }else if ([title containsString:@"继续支付"]) {
        [self _continue_to_pay:order_dic];
    }
}

-(void)_continue_to_pay:(NSDictionary *)order_dic{
    
    NSMutableDictionary *params = @{}.mutableCopy;
    [params setValue:order_dic[@"order_id"] forKey:@"order_id"];
    
    [HttpClient GET:@"order/pay_notify" parameters:params success:^(id  _Nonnull json) {
        
        NSMutableDictionary *dic = json[@"data"];
        
        dic[@"order_goods_list"] = order_dic[@"order_goods_list"];
        
        [self.dataArray replaceObjectAtIndex:[self.dataArray indexOfObject:order_dic] withObject:dic];
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(void)_confirm_delivery:(NSDictionary *)order_dic{
    
    NSMutableDictionary *params = @{}.mutableCopy;
    [params setValue:order_dic[@"order_id"] forKey:@"order_id"];
    
    [HttpClient GET:@"order/confirm_delivery" parameters:params success:^(id  _Nonnull json) {
        
        NSMutableDictionary *dic = json[@"data"];
        
        dic[@"order_goods_list"] = order_dic[@"order_goods_list"];
        
        [self.dataArray replaceObjectAtIndex:[self.dataArray indexOfObject:order_dic] withObject:dic];
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(void)to_shop_vc:(UIButton *)sender{
    
    NSDictionary *section_dic = _dataArray[sender.tag];
    
    ShopTabController *vc = [[ShopTabController alloc]init];
    vc.shop_id = section_dic[@"shop_id"];
    
    [self.navigationController pushViewController:vc animated:YES];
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
