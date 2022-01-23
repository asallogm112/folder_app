//
//  ShoppingCartController.m
//  Folder
//
//  Created by chen on 2021/4/21.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "ShoppingCartController.h"
#import "HttpClient.h"
#import "ShoppingCartGoodsCell.h"
#import "ImagesDetailController.h"
#import "ConfirmOrderController.h"
#import "CartSectionHeaderView.h"
#import "ShopViewController.h"
#import "ShopTabController.h"


@interface ShoppingCartController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, strong) NSArray *section_shop_list;

@property (nonatomic, strong) NSMutableArray *cart_id_array;

@property (weak, nonatomic) IBOutlet UIButton *check_all_btn;
@property (weak, nonatomic) IBOutlet UILabel *total_label;
@property (weak, nonatomic) IBOutlet UIButton *go_btn;

@end

@implementation ShoppingCartController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"ShoppingCartGoodsCell" bundle:nil] forCellReuseIdentifier:@"ShoppingCartGoodsCell"];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"CartSectionHeaderView" bundle:nil] forHeaderFooterViewReuseIdentifier:@"CartSectionHeaderView"];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    [self fetch_data];
}

-(void)fetch_data{
    
    [HttpClient GET:@"user/cart_list" parameters:@{} success:^(id  _Nonnull json) {
         
        NSArray *data = json[@"data"];
        self.section_shop_list = data;
        [self.tableview reloadData];
        
        [self update_check_all_btn];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return _section_shop_list.count;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    NSDictionary *section_dic = _section_shop_list[section];
    NSArray *shop_goods_list = section_dic[@"shop_goods_list"];
    
    return shop_goods_list.count;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 12 + 26 + 12;
}

-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{
    
    NSDictionary *section_dic = _section_shop_list[section];
    
    CartSectionHeaderView *view = [tableView dequeueReusableHeaderFooterViewWithIdentifier:@"CartSectionHeaderView"];
    
    [view fill_view:section_dic];
    
    view.shop_btn.tag = section;
    [view.shop_btn addTarget:self action:@selector(to_shop_vc:) forControlEvents:(UIControlEventTouchUpInside)];
    
    return view;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *section_dic = _section_shop_list[indexPath.section];
    NSArray *shop_goods_list = section_dic[@"shop_goods_list"];
    
    NSDictionary *cart_dic = shop_goods_list[indexPath.row];
    
    ShoppingCartGoodsCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ShoppingCartGoodsCell"];
    
    [cell fill_view:cart_dic];
    
    if ([_cart_id_array containsObject:cart_dic[@"cart_id"]]) {
        [cell.check_btn setImage:[UIImage imageNamed:@"check_circle_s"] forState:UIControlStateNormal];
    }else{
        [cell.check_btn setImage:[UIImage imageNamed:@"check_circle_n"] forState:UIControlStateNormal];
    }
    
    cell.check_btn.tag = indexPath.section * 1000 + indexPath.row;
    [cell.check_btn addTarget:self action:@selector(check_goods:) forControlEvents:(UIControlEventTouchUpInside)];
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section >= _section_shop_list.count) {
        return;
    }
    
    NSDictionary *section_dic = _section_shop_list[indexPath.section];
    NSArray *shop_goods_list = section_dic[@"shop_goods_list"];
    
    NSDictionary *cart_dic = shop_goods_list[indexPath.row];
    
    ImagesDetailController *vc = [[ImagesDetailController alloc]init];
    vc.goods_id = cart_dic[@"goods_id"];
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)to_shop_vc:(UIButton *)sender{
    
    NSDictionary *section_dic = _section_shop_list[sender.tag];
    
    ShopTabController *vc = [[ShopTabController alloc]init];
    vc.shop_id = section_dic[@"shop_id"];
    
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)check_goods:(UIButton *)sender{
    
    NSInteger tag = sender.tag;
    
    NSInteger section = tag / 1000;
    NSInteger row = tag % 1000;
    
    if (section >= self.section_shop_list.count) {
        return;
    }
 
    NSDictionary *section_dic = _section_shop_list[section];
    NSArray *shop_goods_list = section_dic[@"shop_goods_list"];
    
    NSDictionary *cart_dic = shop_goods_list[row];
    
    NSString *cart_id = cart_dic[@"cart_id"];
    
    if ([self.cart_id_array containsObject:cart_id]) {
        [_cart_id_array removeObject:cart_id];
    }else{
        [_cart_id_array addObject:cart_id];
    }
    [self.tableview reloadData];
    
    [self update_check_all_btn];
}

-(void)update_check_all_btn{
    
    BOOL selectAll = self.section_shop_list.count > 0; //购物车有 goods
    
    for (NSDictionary *section_dic in self.section_shop_list) {
        
        NSArray *shop_goods_list = section_dic[@"shop_goods_list"];
        
        for (NSDictionary *cart_dic in shop_goods_list) {
            
            if ([self.cart_id_array containsObject:cart_dic[@"cart_id"]] == NO) {
                selectAll = NO;
                break;
            }
        }
    }
    
    if (selectAll) {
        [self.check_all_btn setImage:[UIImage imageNamed:@"check_circle_s"] forState:(UIControlStateNormal)];
    }else{
        [self.check_all_btn setImage:[UIImage imageNamed:@"check_circle_n"] forState:(UIControlStateNormal)];
    }
    NSString *title = [NSString stringWithFormat:@"去结算(%zd)",self.cart_id_array.count];
    self.go_btn.titleLabel.text = title;
    [self.go_btn setTitle:title forState:(UIControlStateNormal)];
}

- (IBAction)check_all_clicked:(id)sender {
    
    BOOL selectAll = YES;
    for (NSDictionary *section_dic in self.section_shop_list) {
        
        NSArray *shop_goods_list = section_dic[@"shop_goods_list"];
        
        for (NSDictionary *cart_dic in shop_goods_list) {
            
            if ([self.cart_id_array containsObject:cart_dic[@"cart_id"]] == NO) {
                selectAll = NO;
                break;
            }
        }
    }
    
    selectAll = !selectAll; //点击 取反
    
    if (selectAll) {
        
        [self.cart_id_array removeAllObjects];
        for (NSDictionary *section_dic in self.section_shop_list) {
            
            NSArray *shop_goods_list = section_dic[@"shop_goods_list"];
            
            for (NSDictionary *cart_dic in shop_goods_list) {
                
                [self.cart_id_array addObject:cart_dic[@"cart_id"]];
            }
        }
        
    }else{
         
        [self.cart_id_array removeAllObjects];
    }
    
    [self.tableview reloadData];
    
    [self update_check_all_btn];
}

- (IBAction)go_confirm:(id)sender {
    
    if (_cart_id_array.count == 0) {
        return;
    }
    
    [HttpClient GET:@"order/confirm_order" parameters:@{@"cart_id_list":[self.cart_id_array componentsJoinedByString:@","]} success:^(id  _Nonnull json) {
        
        NSDictionary *data_dic = json[@"data"];
        
        ConfirmOrderController *vc = [[ConfirmOrderController alloc]init];
        vc.data_dic = data_dic;
        
        [self.navigationController pushViewController:vc animated:YES];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [self.view endEditing:YES];
}

//-(NSMutableArray *)section_shop_list{
//    if (_section_shop_list == nil) {
//        _section_shop_list = [NSMutableArray new];
//    }
//    return _section_shop_list;
//}

-(NSMutableArray *)cart_id_array{
    if (_cart_id_array == nil) {
        _cart_id_array = [NSMutableArray new];
    }
    return _cart_id_array;
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

@end
