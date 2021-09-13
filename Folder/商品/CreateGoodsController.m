//
//  CreateGoodsController.m
//  Folder
//
//  Created by chen on 2021/1/20.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "CreateGoodsController.h"
#import "PublishCycleCell.h"
#import "KeyValueTableCell.h"
#import "TextFieldController.h"
#import "TextFieldArrayController.h" 
#import "GoodsPromoteCell.h"
#import "GoodsAttentionCell.h"
#import "AddSkuSpecController.h"
#import "DetailImageCell.h"
#import "AssetAlbumModel.h"
#import "PhotoPickerController.h"
#import "HttpClient.h"
#import <MJExtension.h>
#import "SkuSpecModel.h"

@interface CreateGoodsController ()<UITableViewDataSource,UITableViewDelegate,UICollectionViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (nonatomic, strong) NSMutableDictionary *goods_dic;

@property (nonatomic, strong) NSMutableArray *banner_array;
@property (nonatomic, strong) NSMutableArray *detail_image_array;

@property (nonatomic, strong) NSMutableArray *sku_spec_array;
@property (nonatomic, strong) NSMutableDictionary *sku_item_array_dic;
@property (nonatomic, strong) NSMutableDictionary *sku_item_price_dic;

@property (weak, nonatomic) IBOutlet UIButton *apply_btn;

@end

@implementation CreateGoodsController

- (void)viewDidLoad {
    [super viewDidLoad];
     
    self.banner_array = [NSMutableArray new];
    self.detail_image_array = [NSMutableArray new];
      
    [self.tableview registerNib:[UINib nibWithNibName:@"PublishCycleCell" bundle:nil] forCellReuseIdentifier:@"PublishCycleCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"KeyValueTableCell" bundle:nil] forCellReuseIdentifier:@"KeyValueTableCell"];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"GoodsPromoteCell" bundle:nil] forCellReuseIdentifier:@"GoodsPromoteCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"GoodsAttentionCell" bundle:nil] forCellReuseIdentifier:@"GoodsAttentionCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"DetailImageCell" bundle:nil] forCellReuseIdentifier:@"DetailImageCell"];

}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 10;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
     
    if (section == 3) {
        
        NSArray *array = self.goods_dic[@"promotion_list"];
        return array.count;
        
    }else if (section == 5){
        
        NSArray *array = self.goods_dic[@"attention_list"];
        return array.count;
        
    }else if (section == [self numberOfSectionsInTableView:tableView] - 1){
        
        return 1;
    }
    return 1;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.section == 0) {
        PublishCycleCell *cell = [tableView dequeueReusableCellWithIdentifier:@"PublishCycleCell"];
        
        cell.title_label.text = @"商品图片";
        cell.delegate = self;
        cell.numberOfItems = 6;
        cell.collectionview.tag = indexPath.section;
        cell.dataSource = self.banner_array;
        
        return cell;
    }else if (indexPath.section == 1) {
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        cell.key_label.text = @"商品名称";
        cell.value_label.text = self.goods_dic[@"title"] ? : @"点击设置";
        
        return cell;
    }else if (indexPath.section == 2) {
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        cell.key_label.text = @"商品活动";
        if (self.goods_dic[@"promotion_list"] == nil) {
            cell.value_label.text = @"点击设置";
        }
         
        return cell;
    }else if (indexPath.section == 3) {
        GoodsPromoteCell *cell = [tableView dequeueReusableCellWithIdentifier:@"GoodsPromoteCell"];
        
        NSArray *array = self.goods_dic[@"promotion_list"];
        cell.text_label.text = array[indexPath.row];
          
        return cell;
    }else if (indexPath.section == 4) {
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        cell.key_label.text = @"用户须知";
        if (self.goods_dic[@"attention_list"] == nil) {
            cell.value_label.text = @"点击设置";
        }
        
        return cell;
    }else if (indexPath.section == 5){
        
        GoodsAttentionCell *cell = [tableView dequeueReusableCellWithIdentifier:@"GoodsAttentionCell"];
        NSArray *array = self.goods_dic[@"attention_list"];
         
        cell.title_label.text = array[indexPath.row];
        
        return cell;
    }else if (indexPath.section == 6) {
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        cell.key_label.text = @"商品规格";
        cell.value_label.text = @"点击设置";
        if (self.sku_spec_array.count > 0) {
            cell.value_label.text = [self.sku_spec_array componentsJoinedByString:@" , "];
        }
         
        return cell;
    }else if (indexPath.section == 7) {
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        cell.key_label.text = @"商品价格";
        cell.value_label.text = @"点击设置";
        if (self.goods_dic[@"price"]) {
            cell.value_label.text = [NSString stringWithFormat:@"¥%@",self.goods_dic[@"price"]];
        }
         
        return cell;
    }else if (indexPath.section == 8) {
        KeyValueTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"KeyValueTableCell"];
        
        cell.key_label.text = @"商品库存";
        cell.value_label.text = self.goods_dic[@"stock"] ? : @"点击设置";
         
        return cell;
    }else{
        PublishCycleCell *cell = [tableView dequeueReusableCellWithIdentifier:@"PublishCycleCell"];
        
        cell.title_label.text = @"图文详情";
        cell.delegate = self;
        cell.numberOfItems = 9;
        cell.collectionview.tag = indexPath.section;
        cell.dataSource = self.detail_image_array;

        return cell;
    }
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    if (indexPath.section == 1) {
        
        TextFieldController *vc = [[TextFieldController alloc]init];
        vc.inputted_text = self.goods_dic[@"title"];
        vc.title_label_text = @"商品名称";
        
        [self.navigationController pushViewController:vc animated:YES];
        vc.callbackBlock = ^(NSString * _Nonnull input_text) {
            
            [self.goods_dic addEntriesFromDictionary:@{@"title":input_text}];
            [self.tableview reloadData];
        };
    }else if (indexPath.section == 2) {
        
        TextFieldArrayController *vc=[[TextFieldArrayController alloc]init];
        vc.title_label_text = @"填写商品活动内容";
        vc.title_array = self.goods_dic[@"promotion_list"];
        [self.navigationController pushViewController:vc animated:YES];

        vc.callbackBlock = ^(NSArray * _Nonnull title_array) {
            
            [self.goods_dic addEntriesFromDictionary:@{@"promotion_list":title_array}];
            [self.tableview reloadData];
        };
    }else if(indexPath.section == 4){//描述
        
        TextFieldArrayController *vc=[[TextFieldArrayController alloc]init];
        vc.title_label_text = @"填写用户须知";
        vc.title_array = self.goods_dic[@"attention_list"];
        [self.navigationController pushViewController:vc animated:YES];

        vc.callbackBlock = ^(NSArray * _Nonnull title_array) {
            
            [self.goods_dic addEntriesFromDictionary:@{@"attention_list":title_array}];
            [self.tableview reloadData];
        };
    }else if(indexPath.section == 6){//sku
        
        AddSkuSpecController *vc = [[AddSkuSpecController alloc]init];
        vc.sku_spec_array = self.sku_spec_array;
        vc.sku_item_array_dic = self.sku_item_array_dic;
        [self.navigationController pushViewController:vc animated:YES];
        
        vc.callbackBlock = ^(NSMutableArray * _Nonnull sku_spec_array, NSMutableDictionary * _Nonnull sku_item_array_dic, NSMutableDictionary * _Nonnull sku_item_price_dic) {
            
            self.sku_spec_array = [sku_spec_array mutableCopy];
            self.sku_item_array_dic = [sku_item_array_dic mutableCopy];
            self.sku_item_price_dic = [sku_item_price_dic mutableCopy];
            [self.tableview reloadData];
        };
    }else if (indexPath.section == 7){
        
        TextFieldController *vc = [[TextFieldController alloc]init];
        vc.inputted_text = self.goods_dic[@"price"];
        vc.title_label_text = @"商品价格";
        vc.keyboardType = UIKeyboardTypeDecimalPad;
        
        [self.navigationController pushViewController:vc animated:YES];
        vc.callbackBlock = ^(NSString * _Nonnull input_text) {
            
            [self.goods_dic addEntriesFromDictionary:@{@"price":input_text}];
            [self.tableview reloadData];
        };
    }else if (indexPath.section == 8){
        
        TextFieldController *vc = [[TextFieldController alloc]init];
        vc.inputted_text = self.goods_dic[@"stock"];
        vc.title_label_text = @"商品库存";
        vc.keyboardType = UIKeyboardTypeNumberPad;
        
        [self.navigationController pushViewController:vc animated:YES];
        vc.callbackBlock = ^(NSString * _Nonnull input_text) {
            [self.goods_dic addEntriesFromDictionary:@{@"stock":input_text}];
            [self.tableview reloadData];
        };
    }
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSInteger section = collectionView.tag;
    if (section == 0) { //banner
        
        PhotoPickerController *vc = [[PhotoPickerController alloc]init];
        vc.media_type = PHAssetMediaTypeImage;
        
        InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
        
        [self presentViewController:navi animated:YES completion:nil];
        
        vc.selectAssetsBlock = ^(NSArray * _Nonnull assetArray) {
            [self.banner_array addObjectsFromArray:assetArray];
            [self.tableview reloadData];
        };
    }else{ //detail
        
        PhotoPickerController *vc = [[PhotoPickerController alloc]init];
        vc.media_type = PHAssetMediaTypeImage;
        
        InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
        
        [self presentViewController:navi animated:YES completion:nil];
        
        vc.selectAssetsBlock = ^(NSArray * _Nonnull assetArray) {
            [self.detail_image_array addObjectsFromArray:assetArray];
            [self.tableview reloadData];
        };
    }
}

- (IBAction)apply:(UIButton *)sender {
    
    //参数验证 todo
    if (self.banner_array.count == 0) {
        [Toast showWithText:@"请选择商品主图" inView:self.view];
        return;
    }
    
    if (self.detail_image_array.count == 0) {
        [Toast showWithText:@"请选择商品详情图片" inView:self.view];
        return;
    }
     
    [self add_sku_spec_list];
    
    [self add_sku_price_list];
    
//    self.apply_btn.enabled = NO;
    
    NSTimeInterval timestamp = [[NSDate date] timeIntervalSince1970] + arc4random_uniform(100 * 10000);
    NSString *banner_id = [[NSString stringWithFormat:@"%f",timestamp] stringByReplacingOccurrencesOfString:@"." withString:@"_"];
    
    self.goods_dic[@"banner_id"] = banner_id;
    
    [HttpClient uploadAssetImages:self.banner_array directory:@"web" image_id:banner_id success:^(NSArray * _Nonnull imageDicArray) {
        
        self.goods_dic[@"banner_list"] = imageDicArray;
        [self create_goods];
        NSLog(@"   ---   :   %@ ---   ",@"banner_array");
        
    } failure:^(NSError * _Nonnull error) {
        
        self.apply_btn.enabled = YES;
    }];
    
    //详情图
    NSTimeInterval timestamp_2 = [[NSDate date] timeIntervalSince1970] + arc4random_uniform(1000 * 10000);
    NSString *detail_image_id = [[NSString stringWithFormat:@"%f",timestamp_2] stringByReplacingOccurrencesOfString:@"." withString:@"_"];
    self.goods_dic[@"detail_image_id"] = detail_image_id;
      
    [HttpClient uploadAssetImages:self.detail_image_array directory:@"web" image_id:detail_image_id success:^(NSArray * _Nonnull imageDicArray) {
        
        self.goods_dic[@"detail_image_list"] = imageDicArray;
        [self create_goods];
        NSLog(@"   ---   :   %@ ---   ",@"detail_image_array");
        
    } failure:^(NSError * _Nonnull error) {
        
        self.apply_btn.enabled = YES;
    }];
    
}

-(void)create_goods{
    
    if (self.goods_dic[@"title"] == nil ) {
        [Toast showWithText:@"请填写 商品名称" inView:self.view];
        return;
    }
    if (self.goods_dic[@"price"] ==nil ) {
        [Toast showWithText:@"请填写 商品价格" inView:self.view];
        return;
    }
    
    if (self.goods_dic[@"banner_list"] && self.goods_dic[@"detail_image_list"]) {
        
        NSLog(@"   ---   :   %@ ---   ",@"call api");
        
        [HttpClient POST:@"shop/create_goods" parameters:self.goods_dic success:^(id  _Nonnull json) {
             
            [self.navigationController popViewControllerAnimated:YES];
            
        } failure:^(NSError * _Nonnull error) {

            self.apply_btn.enabled = YES;
        }];
    }
}

-(void)add_sku_spec_list{
    
    NSMutableArray *sku_item_array = [NSMutableArray new];
     
    if (self.sku_spec_array.count == 2) { //color && size
        
        NSString *color = self.sku_spec_array[0];
        NSArray *color_array = self.sku_item_array_dic[color];
        
        SkuSpecModel *sku_item = [[SkuSpecModel alloc]init];
        sku_item.title = color;
        sku_item.is_sku_section = @"1";
        sku_item.sort_weight = 0;
        [sku_item_array addObject:sku_item.mj_keyValues];
        
        
        NSString *size = self.sku_spec_array[1];
        NSArray *size_array = self.sku_item_array_dic[size];
        
        
        SkuSpecModel *sku_item_2 = [[SkuSpecModel alloc]init];
        sku_item_2.title = size;
        sku_item_2.is_sku_section = @"1";
        sku_item_2.sort_weight = 1;
        [sku_item_array addObject:sku_item_2.mj_keyValues];
        
        for (NSString *sku in color_array) {
             
            SkuSpecModel *sku_item = [[SkuSpecModel alloc]init];
            sku_item.title = sku;
            sku_item.is_sku_section = @"0";
            sku_item.belong_to = color;
            [sku_item_array addObject:sku_item.mj_keyValues];
        }
        
        for (NSString *sku in size_array) {
             
            SkuSpecModel *sku_item = [[SkuSpecModel alloc]init];
            sku_item.title = sku;
            sku_item.is_sku_section = @"0";
            sku_item.belong_to = size;
            [sku_item_array addObject:sku_item.mj_keyValues];
        }
    }
    if (sku_item_array.count > 0) {
        self.goods_dic[@"sku_spec_list"] = sku_item_array;
    }
}

-(void)add_sku_price_list{
    
    NSMutableArray *sku_price_array = [NSMutableArray new];
     
    if (self.sku_spec_array.count == 2) { //color && size
        
        NSString *color = self.sku_spec_array[0];
        NSArray *color_array = self.sku_item_array_dic[color];
        
        NSString *size = self.sku_spec_array[1];
        NSArray *size_array = self.sku_item_array_dic[size];
        
        for (NSString *white in color_array) {
            
            for (NSString *size_41 in size_array) {
                
                NSString *key = [NSString stringWithFormat:@"%@,%@",white, size_41];
                SkuPriceModel *price = self.sku_item_price_dic[key];
                [sku_price_array addObject:price.mj_keyValues];
            }
        }
    }else if (self.sku_spec_array.count == 1) { //color
        
        NSArray *color_array = self.sku_spec_array[0];
        
        for (NSString *white in color_array) {
            NSString *key = [NSString stringWithFormat:@"%@",white];
            SkuPriceModel *price = self.sku_item_price_dic[key];
            [sku_price_array addObject:price.mj_keyValues];
        }
    }
    if (sku_price_array.count > 0) {
        self.goods_dic[@"sku_price_list"] = sku_price_array;
    }
}

-(NSMutableDictionary *)goods_dic{
    if (_goods_dic == nil) {
        _goods_dic = [NSMutableDictionary new];
        _goods_dic[@"shop_id"] = self.shop_id;
    }
    return _goods_dic;
}
-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}

@end
