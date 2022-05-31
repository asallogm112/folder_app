//
//  ShopManageController.m
//  Folder
//
//  Created by chen on 2022/3/25.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "ShopManageController.h"
#import "ShopManageCell.h"
#import "HttpClient.h"
#import "ShopCategoryCell_Image.h"
#import <SDWebImage.h>
#import "StepShopLocationController.h"
#import "ShopCreateProgressController.h"
#import "CreateGoodsProgressController.h"
#import "CreateShopController.h"
#import "ShopCreateProgressController.h"

#import "UserEntity.h"
#import "CategoryManagerController.h"


@interface ShopManageController ()<UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;

@property (nonatomic, strong) NSArray *section_array;

@end

@implementation ShopManageController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ShopManageCell" bundle:nil] forCellWithReuseIdentifier:@"ShopManageCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"ShopCategoryCell_Image" bundle:nil] forCellWithReuseIdentifier:@"ShopCategoryCell_Image"];

    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc]init];
    layout.minimumLineSpacing = 0;
    layout.minimumInteritemSpacing = 0;
    layout.sectionInset = UIEdgeInsetsMake(10, 12, 10, 12);
    self.collectionview.collectionViewLayout = layout;
    
    [self fetch_data];
}

-(void)fetch_data{
    
    [HttpClient GET:@"shop/shop_manage_list" parameters:@{} success:^(id  _Nonnull json) {
        
        self.section_array = json[@"data"];
        [self.collectionview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView{
    return self.section_array.count;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    
    NSDictionary *dic = self.section_array[section];
    NSArray *section_item_list = dic[@"section_item_list"];
    
    return section_item_list.count;
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    UICollectionViewFlowLayout *layout = (UICollectionViewFlowLayout *)collectionViewLayout;

    if (indexPath.section == 0) {
        
        return CGSizeMake((width - layout.sectionInset.left - layout.sectionInset.right)/2.0, 165);
    }else{
        
        return CGSizeMake((width - layout.sectionInset.left - layout.sectionInset.right)/4.0, 100);
    }
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *section = self.section_array[indexPath.section];
    NSArray *section_item_list = section[@"section_item_list"];
    
    NSDictionary *dic = section_item_list[indexPath.row];
    
    if (indexPath.section == 0) {
        
        ShopManageCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ShopManageCell" forIndexPath:indexPath];
        
        [cell.icon_image sd_setImageWithURL:[NSURL URLWithString:dic[@"icon_url"]]];
        cell.title_label.text = dic[@"title"];
        cell.subtitle_label.text = dic[@"subtitle"];
        
        return cell;
    }else{
        
        ShopCategoryCell_Image *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ShopCategoryCell_Image" forIndexPath:indexPath];
        
        [cell.image_view sd_setImageWithURL:[NSURL URLWithString:dic[@"icon_url"]]];
        cell.title_label.text = dic[@"title"];
        
        return cell;
    }
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *section = self.section_array[indexPath.section];
    NSArray *section_item_list = section[@"section_item_list"];
    NSDictionary *dic = section_item_list[indexPath.row];
    
    if ([dic[@"title"] containsString:@"店铺信息"]) {
        
        ShopCreateProgressController *vc = [[ShopCreateProgressController alloc]init];
        [self.navigationController pushViewController:vc animated:YES];
    }
    else if ([dic[@"title"] containsString:@"分类"]) {
        
        CategoryManagerController *vc = [[CategoryManagerController alloc]init];
        vc.shop_id = UserEntity.sharedUser.user_id;
        [self.navigationController pushViewController:vc animated:YES];
    }
}

- (IBAction)publish_goods:(id)sender {
    
    CreateGoodsProgressController *vc = [[CreateGoodsProgressController alloc]init];
    
    [self.navigationController pushViewController:vc animated:YES];
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}
@end
