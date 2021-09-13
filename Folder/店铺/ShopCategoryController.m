//
//  ShopCategoryController.m
//  Folder
//
//  Created by chen on 2020/4/21.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ShopCategoryController.h"
#import "HttpClient.h"
#import "ShopCategoryItemCell.h"
#import "NewCategoryPopView.h"
#import "CategoryGoodsCell.h"
#import "AllGoodsPopView.h"
#import "AlignLeftFlowLayout.h"

#import "ImagesDetailController.h"
#import "VideoDetailController.h"
#import "GoodsDetailController.h"

@interface ShopCategoryController ()<UITableViewDataSource,UITableViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;

@property (nonatomic, strong) NSArray *all_goods_list;
@property (nonatomic, strong) NSArray *category_list;

@property (nonatomic, assign) NSInteger selected_category_index;

@property (nonatomic, strong) NSMutableDictionary *filter_goods_dic;

@property (nonatomic, strong) AllGoodsPopView *all_goods_pop_view;
@property (nonatomic, strong) NewCategoryPopView *new_category_pop_view;

@end

@implementation ShopCategoryController

- (void)viewDidLoad {
    [super viewDidLoad];
     
    [self.tableview registerNib:[UINib nibWithNibName:@"ShopCategoryItemCell" bundle:nil] forCellReuseIdentifier:@"ShopCategoryItemCell"];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"CategoryGoodsCell" bundle:nil] forCellWithReuseIdentifier:@"CategoryGoodsCell"];
    
    AlignLeftFlowLayout *layout = [[AlignLeftFlowLayout alloc]init];
    layout.minimumLineSpacing = 6;
    layout.minimumInteritemSpacing = 6;
    layout.sectionInset = UIEdgeInsetsMake(6, 6, 6, 6);
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    CGFloat item_width = (width - 100 - layout.minimumInteritemSpacing - layout.sectionInset.left - layout.sectionInset.right) / 2;
    
    layout.itemSize = CGSizeMake(item_width, item_width * 3 / 4 + 8 + 36 + 8 + 21 + 8);
    self.collectionview.collectionViewLayout = layout;
     
    [self fetch_data];
}


-(void)fetch_data{
    
    [HttpClient GET:@"shop/category_list" parameters:@{@"shop_id":self.shop_id} success:^(id json) {
        
        [self.filter_goods_dic removeAllObjects];
        
        self.all_goods_list = json[@"data"][@"goods_list"];
        self.category_list = json[@"data"][@"category_list"];
        
        [self filter_goods];
        
        [self.tableview reloadData];
        [self.collectionview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
         
    }];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{

    return self.category_list.count + 1; //最后一个 新增按钮
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    ShopCategoryItemCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ShopCategoryItemCell"];
    
    if (indexPath.row == self.category_list.count) {
        
        cell.indicator_view.hidden = YES;
        cell.title_label.text = @"点击新增";
        cell.sub_label.text = @"";
        cell.title_label.textColor = [UIColor redColor];
        cell.contentView.backgroundColor = [UIColor colorNamed:@"bg_234_44"];
        
    }else{
        NSDictionary *dic = self.category_list[indexPath.row];
        NSString *category_id = dic[@"category_id"];
        
        NSArray *category_goods = _filter_goods_dic[category_id];
        
        cell.sub_label.text = [NSString stringWithFormat:@"(%zd)",category_goods.count];
        
        cell.title_label.text = dic[@"name"];
        cell.title_label.textColor = [UIColor colorNamed:@"font_222_fff"];
        
        if (self.selected_category_index == indexPath.row) {
            cell.contentView.backgroundColor = [UIColor colorNamed:@"bg_234_111"];
            cell.indicator_view.hidden = NO;
        }else{
            cell.contentView.backgroundColor = [UIColor colorNamed:@"bg_234_222"];
            cell.indicator_view.hidden = YES;
        }
    }
    
    return cell;
}

//collection delegate
-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    
    if (_selected_category_index >= self.category_list.count) {
        return 0;
    }
    
    NSDictionary *category = self.category_list[self.selected_category_index];
    NSString *category_id = category[@"category_id"];
    
    NSArray *goods_list = self.filter_goods_dic[category_id];
    return goods_list.count;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *category = self.category_list[self.selected_category_index];
    NSString *category_id = category[@"category_id"];
    
    NSArray *goods_list = self.filter_goods_dic[category_id];
    NSDictionary *dic = goods_list[indexPath.row];
    
    CategoryGoodsCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"CategoryGoodsCell" forIndexPath:indexPath];
    
    [cell fill_view:dic];
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.row == self.category_list.count) {
        [self.new_category_pop_view showAnimated];
    }else{
        self.selected_category_index = indexPath.row;
        [tableView reloadData];
        [self.collectionview reloadData];
    }
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *category = self.category_list[self.selected_category_index];
    NSString *category_id = category[@"category_id"];
    
    NSArray *goods_list = self.filter_goods_dic[category_id];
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

-(void)filter_goods{
    
    if (self.category_list.count == 0) {
        return;
    }
    
    for (NSDictionary *category_dic in self.category_list) {
        
        NSString *category_id = category_dic[@"category_id"];
        
        NSMutableArray *goods_array = _filter_goods_dic[category_id];
         
        if (goods_array.count == 0) {
            
            goods_array = [NSMutableArray new];
            
            for (NSDictionary *goods_dic in self.all_goods_list) {
                
                if ([category_id isEqualToString:goods_dic[@"category_id"]]) {
                    [goods_array addObject:goods_dic];
                }
            }
            [self.filter_goods_dic setValue:goods_array forKey:category_id];
        }
    }
    [self.collectionview reloadData];
}

- (IBAction)add_goods:(id)sender {
    
    NSDictionary *category = self.category_list[self.selected_category_index];
    NSString *category_id = category[@"category_id"];
    
    _all_goods_pop_view.category_id = category_id;
    [self.all_goods_pop_view showAnimated];
}

-(NewCategoryPopView *)new_category_pop_view{
    if (_new_category_pop_view == nil) {
        _new_category_pop_view = [[UINib nibWithNibName:@"NewCategoryPopView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
        _new_category_pop_view.shop_id = self.shop_id;
        
        __weak typeof(self) ws = self;
        _new_category_pop_view.callbackBlock = ^{
            __strong typeof(self) self = ws;
            [self fetch_data];
        };
    }
    return _new_category_pop_view;
}

-(AllGoodsPopView *)all_goods_pop_view{
    if (_all_goods_pop_view == nil) {
        _all_goods_pop_view = [[UINib nibWithNibName:@"AllGoodsPopView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    }
    
    _all_goods_pop_view.all_goods_list = self.all_goods_list;
    
    __weak typeof(self) ws = self;
    _all_goods_pop_view.callbackBlock = ^{
        __strong typeof(self) self = ws;
        [self fetch_data];
    };
    return _all_goods_pop_view;
}

-(NSMutableDictionary *)filter_goods_dic{
    if (_filter_goods_dic == nil) {
        _filter_goods_dic = [NSMutableDictionary new];
    }
    return _filter_goods_dic;
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}

@end
