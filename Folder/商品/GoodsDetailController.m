//
//  GoodsDetailController.m
//  Folder
//
//  Created by chen on 2020/4/1.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "GoodsDetailController.h"
#import "BannerTableCell.h"
#import "DetailNamePriceCell.h"
#import "DetailPromotionCell.h"
#import "DetailDescribeCell.h"
#import "DetailImageCell.h"
#import <SDWebImage.h>
#import "HttpClient.h"
#import "SkuListPopView.h"
#import "ChatViewController.h"

@interface GoodsDetailController ()<UITableViewDataSource,UITableViewDelegate,UICollectionViewDelegate>

@property (weak, nonatomic) IBOutlet UIView *navi_view;
@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (nonatomic, strong) NSMutableDictionary *goods_dic;
@property (weak, nonatomic) IBOutlet UIButton *buy_btn;
@property (weak, nonatomic) IBOutlet UIButton *cart_btn;

@property (nonatomic, strong) SkuListPopView *sku_pop_view;
@end

@implementation GoodsDetailController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"BannerTableCell" bundle:nil] forCellReuseIdentifier:@"BannerTableCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"DetailNamePriceCell" bundle:nil] forCellReuseIdentifier:@"DetailNamePriceCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"DetailPromotionCell" bundle:nil] forCellReuseIdentifier:@"DetailPromotionCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"DetailDescribeCell" bundle:nil] forCellReuseIdentifier:@"DetailDescribeCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"DetailImageCell" bundle:nil] forCellReuseIdentifier:@"DetailImageCell"];
    
    [self fetch_data];
}

-(void)fetch_data{
    [HttpClient GET:@"goods/goods_detail" parameters:@{@"goods_id":self.goods_id} success:^(id  _Nonnull json) {
        
        self.goods_dic = json[@"data"];
         
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}
 
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    if (self.goods_dic[@"goods_id"]) {
        return 5;
    }
    return 0;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if (section == 0) { //banner图片
        
        return 1;
        
    }else if (section == 1) { //名称 和 价格
        
        return 1;
        
    }else if (section == 2) { //优惠活动
        
        NSArray *promotions = [self.goods_dic objectForKey:@"promotions"];
        return promotions.count;
        
    }else if (section == 3){ //商品描述
        
        NSArray *descriptions = [self.goods_dic objectForKey:@"descriptions"];
        return descriptions.count;
        
    }else{ //图片描述
        NSArray *array = self.goods_dic[@"detail_image_list"];
        return array.count;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 0.1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    if (section == 0 || [self tableView:tableView numberOfRowsInSection:section] == 0 || section == [self numberOfSectionsInTableView:tableView] - 1) { //第一个section, 没有rows section 和 最后一个section footer height = 0.1
        return 1;
    }
    return 8;
}
 
-(UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section{
 
    UITableViewHeaderFooterView *footer = [tableView dequeueReusableHeaderFooterViewWithIdentifier:@"footer"];
    if (footer == nil) {
        footer = [[UITableViewHeaderFooterView alloc] initWithReuseIdentifier:@"footer"];
        footer.contentView.backgroundColor = [UIColor groupTableViewBackgroundColor];
    }
    return footer;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) { //banner
        BannerTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"BannerTableCell"];
        NSArray *array = self.goods_dic[@"banner_list"];

        cell.dataSource = array;
        cell.delegate = self;
        
        return cell;
    }else if (indexPath.section == 1){ // 名称价格
        DetailNamePriceCell *cell = [tableView dequeueReusableCellWithIdentifier:@"DetailNamePriceCell"];
        
        [cell fill_view:self.goods_dic];
        
        return cell;
    }else if (indexPath.section == 2){ //优惠活动
        DetailPromotionCell *cell = [tableView dequeueReusableCellWithIdentifier:@"DetailPromotionCell"];
         
        NSArray *promotions = [self.goods_dic objectForKey:@"promotions"];
        
        NSDictionary *model = promotions[indexPath.row];
        cell.content_label.text = model[@"title"];
        
        if (indexPath.row > 0) {
            cell.title_label.hidden = YES;
        }else{
            cell.title_label.hidden = NO;
        }
        
        return cell;
    }else if(indexPath.section == 3){ //商品描述
        DetailDescribeCell *cell = [tableView dequeueReusableCellWithIdentifier:@"DetailDescribeCell"];
         
        NSArray *descriptions = [self.goods_dic objectForKey:@"descriptions"];
        NSDictionary *info = descriptions[indexPath.row];
        cell.title_label.text = info[@"title"];
        cell.describe_label.text = info[@"description"];
        
        return cell;
    }else{ //图片详情
        NSArray *array = self.goods_dic[@"detail_image_list"];
        NSDictionary *dic = array[indexPath.row];
        DetailImageCell *cell = [tableView dequeueReusableCellWithIdentifier:@"DetailImageCell"];
        
        [cell fill_web:dic];
        return cell;
    }
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    //click banner todo
    
}

-(void)scrollViewDidScroll:(UIScrollView *)scrollView{
    CGFloat y = scrollView.contentOffset.y;
    
    CGFloat alpha = (y - 180 - 10)/10.0;
    self.navi_view.alpha = alpha;
}

- (IBAction)buyNow:(id)sender {
    
    NSArray *sku_spec_list = self.goods_dic[@"sku_spec_list"];
    if (sku_spec_list.count > 0) {
        self.sku_pop_view.goods_dic = self.goods_dic;
        [self.sku_pop_view showAnimated];
    }else{
        [self buyNow:nil];
    }
}

- (IBAction)addToCart:(UIButton *)sender {
    
    NSArray *sku_spec_list = self.goods_dic[@"sku_spec_list"];
    if (sku_spec_list.count > 0) {
        self.sku_pop_view.goods_dic = self.goods_dic;
        [self.sku_pop_view showAnimated];
    }else{
        [HttpClient POST:@"cart/add_to_cart" parameters:@{} success:^(id  _Nonnull json) {
            
        } failure:^(NSError * _Nonnull error) {
                
        }];
    }
}

- (IBAction)to_chat_vc:(UIButton *)sender {
    ChatViewController *vc = [[ChatViewController alloc]init];
    
    vc.receiver_id = self.goods_dic[@"shop_id"];
    vc.receiver_name = @"";
    vc.receiver_avatar = @"";
    
    [self.navigationController pushViewController:vc animated:YES];
}

-(SkuListPopView *)sku_pop_view{
    if (_sku_pop_view == nil) {
        _sku_pop_view = [[UINib nibWithNibName:@"SkuListPopView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    }
    return _sku_pop_view;
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

@end
