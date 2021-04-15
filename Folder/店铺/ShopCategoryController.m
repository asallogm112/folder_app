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

@interface ShopCategoryController ()<UITableViewDataSource,UITableViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;

@property (nonatomic, strong) NSArray *all_goods_list;
@property (nonatomic, strong) NSArray *category_list;
@property (nonatomic, assign) NSInteger selected_index;

@property (nonatomic, strong) NSMutableDictionary *filter_goods_dic;

@property (nonatomic, strong) AllGoodsPopView *all_goods_view;
@property (nonatomic, strong) NewCategoryPopView *category_pop_view;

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
    
    layout.itemSize = CGSizeMake(item_width, item_width + 6 + 36 + 6 + 21 + 6);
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

    return self.category_list.count + 1;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    ShopCategoryItemCell *cell=[tableView dequeueReusableCellWithIdentifier:@"ShopCategoryItemCell"];
    
    if (indexPath.row == self.category_list.count) {
        
        cell.indicator.hidden = YES;
        cell.title_label.text = @"点击新增";
        cell.title_label.textColor = [UIColor redColor];
        cell.contentView.backgroundColor = [UIColor groupTableViewBackgroundColor];
    }else{
        NSDictionary *model = self.category_list[indexPath.row];
        
        cell.title_label.text = model[@"name"];
        cell.title_label.textColor = [UIColor blackColor];
        
        if (self.selected_index == indexPath.row) {
            cell.contentView.backgroundColor = [UIColor whiteColor];
            cell.indicator.hidden = NO;
        }else{
            cell.contentView.backgroundColor = [UIColor groupTableViewBackgroundColor];
            cell.indicator.hidden = YES;
        }
    }
    
    return cell;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    
    if (self.category_list.count >= self.selected_index) {
        return 0;
    }
    NSDictionary *category = self.category_list[self.selected_index];
    NSString *category_id = category[@"category_id"];
    
    NSArray *array = self.filter_goods_dic[category_id];
    return array.count;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *category = self.category_list[self.selected_index];
    NSString *category_id = category[@"category_id"];
    
    NSArray *array = self.filter_goods_dic[category_id];
    NSDictionary *dic = array[indexPath.row];
    
    CategoryGoodsCell *cell=[collectionView dequeueReusableCellWithReuseIdentifier:@"CategoryGoodsCell" forIndexPath:indexPath];
    
    [cell fill_view:dic];
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.row == self.category_list.count) {
        [self.category_pop_view showAnimated];
    }else{
        self.selected_index = indexPath.row;
        [tableView reloadData];
        
        [self filter_goods];
    }
}

-(void)filter_goods{
    
    if (self.category_list.count == 0) {
        return;
    }
    NSDictionary *category = self.category_list[self.selected_index];
    NSString *category_id = category[@"category_id"];
    
    NSArray *array = self.filter_goods_dic[category_id];
     
    if (array.count == 0) {
        NSMutableArray *mdata = [NSMutableArray new];
        for (NSDictionary *goods in self.all_goods_list) {
            if ([category_id isEqualToString:goods[@"category_id"]]) {
                [mdata addObject:goods];
            }
        }
        [self.filter_goods_dic setValue:mdata forKey:category_id];
    }
    [self.collectionview reloadData];
}

- (IBAction)add_goods:(id)sender {
    
    NSDictionary *category = self.category_list[self.selected_index];
    NSString *category_id = category[@"category_id"];
    
    self.all_goods_view.category_id = category_id;
    [self.all_goods_view showAnimated];
}

-(NewCategoryPopView *)category_pop_view{
    if (_category_pop_view == nil) {
        _category_pop_view = [[UINib nibWithNibName:@"NewCategoryPopView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
        _category_pop_view.shop_id = self.shop_id;
        
        __weak typeof(self) ws = self;
        _category_pop_view.callback = ^{
            __strong typeof(self) self = ws;
            [self fetch_data];
        };
    }
    return _category_pop_view;
}

-(AllGoodsPopView *)all_goods_view{
    if (_all_goods_view == nil) {
        _all_goods_view = [[UINib nibWithNibName:@"AllGoodsPopView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    }
    
    _all_goods_view.goods_list = self.all_goods_list;
    
    __weak typeof(self) ws = self;
    _all_goods_view.callback = ^{
        __strong typeof(self) self = ws;
        [self fetch_data];
    };
    return _all_goods_view;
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
