//
//  CategoryManagerController.m
//  Folder
//
//  Created by chen on 2022/5/9.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "CategoryManagerController.h"
#import "GoodsTableCell.h"
#import "ShopCategoryItemCell.h"
#import "HttpClient.h"
#import "AddSkuItemCell_Footer.h"
#import <SDWebImage.h>
#import "InputFieldPopView.h"
#import "AllGoodsPopView.h"
#import "ImagesDetailController.h"
#import "VideoDetailController.h"
#import "GoodsDetailController.h"


@interface CategoryManagerController ()<UITableViewDataSource, UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *left_table;

@property (weak, nonatomic) IBOutlet UITableView *right_table;

@property (nonatomic, strong) NSArray *all_goods_list;
@property (nonatomic, strong) NSArray *category_list;
@property (nonatomic, assign) NSInteger selected_category_index;

@property (nonatomic, strong) InputFieldPopView *input_pop_view;
@property (nonatomic, strong) AllGoodsPopView *all_goods_pop_view;
@end

@implementation CategoryManagerController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.left_table registerNib:[UINib nibWithNibName:@"ShopCategoryItemCell" bundle:nil] forCellReuseIdentifier:@"ShopCategoryItemCell"];
    [self.left_table registerNib:[UINib nibWithNibName:@"AddSkuItemCell_Footer" bundle:nil] forCellReuseIdentifier:@"AddSkuItemCell_Footer"];
    
    [self.right_table registerNib:[UINib nibWithNibName:@"GoodsTableCell" bundle:nil] forCellReuseIdentifier:@"GoodsTableCell"];
    [self.right_table registerNib:[UINib nibWithNibName:@"AddSkuItemCell_Footer" bundle:nil] forCellReuseIdentifier:@"AddSkuItemCell_Footer"];
    
    self.right_table.estimatedRowHeight = 130;

    [self fetch_data];
}

-(void)fetch_data{
    
    [HttpClient GET:@"shop/category_list" parameters:@{@"shop_id":self.shop_id} success:^(id json) {
        
        self.all_goods_list = json[@"data"][@"all_goods_list"];
        self.category_list = json[@"data"][@"category_list"];
        
        [self.left_table reloadData];
        [self.right_table reloadData];
        
        [self filter_goods];
        
    } failure:^(NSError * _Nonnull error) {
         
    }];
}

-(void)filter_goods{
    
    if (_category_list.count == 0 || self.all_goods_list.count == 0) {
        return;
    }
    
    for (NSDictionary *dic in self.all_goods_list) {
        
        NSString *category_id = dic[@"category_id"];
        
        if (category_id.length == 0) {
            continue;
        }
        for (NSDictionary *sub_dic in self.category_list) {
            
            if ([category_id isEqualToString:sub_dic[@"category_id"]]) {
                NSMutableArray *goods_list = sub_dic[@"goods_list"];
                
                [goods_list addObject:dic];
                break;
            }
        }
    }
    [self.left_table reloadData];
    [self.right_table reloadData];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    if (self.category_list.count == 0) {
        return 0;
    }
    if (tableView == self.left_table) {
        
        return self.category_list.count + 1;
    }else{
        
        NSDictionary *dic = self.category_list[self.selected_category_index];
        
        NSArray *goods_list = dic[@"goods_list"];
        
        if ([dic[@"name"] containsString:@"全部"]) {
            return goods_list.count;
        }else{
            return goods_list.count + 1;
        }
    }
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (tableView == self.left_table) {
        
        if (indexPath.row == self.category_list.count) { //add cell
            
            AddSkuItemCell_Footer *cell = [tableView dequeueReusableCellWithIdentifier:@"AddSkuItemCell_Footer"];
            
            cell.title_label.text = @"+ 分类";
            cell.title_label.font = [UIFont systemFontOfSize:11];
            cell.title_label.layer.borderColor = [UIColor lightGrayColor].CGColor;
            
            return cell;
        }
        
        ShopCategoryItemCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ShopCategoryItemCell"];
        
        NSDictionary *dic = self.category_list[indexPath.row];
        NSArray *goods_list = dic[@"goods_list"];
        cell.title_label.text = dic[@"name"];
        
        cell.sub_label.text = [NSString stringWithFormat:@"(%zd)",goods_list.count];
        
        if (indexPath.row == self.selected_category_index - 1) {
            
            [cell show_rightBtm_corner];
        }
        else if (indexPath.row == self.selected_category_index) {
            
            [cell show_selected];
            
        }else if (indexPath.row == self.selected_category_index + 1) {
            
            [cell show_rightTop_corner];
        }
        else{
            [cell show_normal];
        }
        return cell;
        
    }else{
        
        NSDictionary *dic = self.category_list[self.selected_category_index];
        NSArray *goods_list = dic[@"goods_list"];
        
        if (indexPath.row == goods_list.count) {
            
            AddSkuItemCell_Footer *cell = [tableView dequeueReusableCellWithIdentifier:@"AddSkuItemCell_Footer"];
            
            cell.title_label.text = @"+ 添加该分类商品";
            
            return cell;
        }
        GoodsTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"GoodsTableCell"];
        
        NSDictionary *sub_dic = goods_list[indexPath.row];
        
        NSDictionary *cover_dic = sub_dic[@"cover_image"];
        [cell.image_view sd_setImageWithURL:[NSURL URLWithString:cover_dic[@"image_url_small"]]];
        
        cell.title_label.text = sub_dic[@"title"];
        cell.price_label.text = sub_dic[@"price"];
        
        return cell;
    }
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (tableView == self.left_table) {
        
        if (indexPath.row == self.category_list.count) {
            [self.input_pop_view showAnimated];
        }
        else{
            self.selected_category_index = indexPath.row;
            [tableView reloadData];
            [self.right_table reloadData];
        }
    }else{
        NSDictionary *dic = self.category_list[self.selected_category_index];
        NSArray *goods_list = dic[@"goods_list"];
        
        if (indexPath.row == goods_list.count) {
            self.all_goods_pop_view.category_id = dic[@"category_id"];
            [self.all_goods_pop_view showAnimated];
        }
        else{
            
            NSDictionary *category = self.category_list[self.selected_category_index];
            
            NSArray *goods_list = category[@"goods_list"];
            NSDictionary *goods_dic = goods_list[indexPath.row];
            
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
    }
}

-(void)post_new_category:(NSString *)name{
    
    NSMutableDictionary *params = [NSMutableDictionary new];
    [params setValue:self.shop_id forKey:@"shop_id"];
    [params setValue:name forKey:@"name"];
    
    [HttpClient GET:@"shop/create_shop_category" parameters:params success:^(id json) {
        
        [self fetch_data];
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(InputFieldPopView *)input_pop_view{
    if (_input_pop_view == nil) {
        _input_pop_view = [[UINib nibWithNibName:@"InputFieldPopView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
        _input_pop_view.shop_id = self.shop_id;
        
        __weak typeof(self) ws = self;
        _input_pop_view.completion = ^(NSString * _Nonnull text) {
            __strong typeof(self) self = ws;
            [self post_new_category:text];
        };
    }
    return _input_pop_view;
}

-(AllGoodsPopView *)all_goods_pop_view{
    if (_all_goods_pop_view == nil) {
        _all_goods_pop_view = [[UINib nibWithNibName:@"AllGoodsPopView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    }
    
    _all_goods_pop_view.all_goods_list = self.all_goods_list;
    
    __weak typeof(self) ws = self;
    _all_goods_pop_view.completion = ^{
        __strong typeof(self) self = ws;
        [self fetch_data];
    };
    return _all_goods_pop_view;
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}
@end
