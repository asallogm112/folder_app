//
//  ShopViewController_v2.m
//  Folder
//
//  Created by chen on 2022/5/7.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "ShopViewController_v2.h"
#import "ShopBannerCell.h"
#import "OkHttp.h"
#import "ShopHeaderView.h"
#import "ShopGoodsCell.h"
#import "GoodsDetailController.h"
#import "ImagesDetailController.h"
#import "VideoDetailController.h"
#import "ShopGoodsCell_Row.h"


@interface ShopViewController_v2 ()<UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (weak, nonatomic) IBOutlet UIView *navi_view;
@property (weak, nonatomic) IBOutlet UILabel *navi_label;

@property (nonatomic, strong) NSMutableDictionary *shop_dic;

@end

@implementation ShopViewController_v2

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ShopBannerCell" bundle:nil] forCellWithReuseIdentifier:@"ShopBannerCell"];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ShopGoodsCell" bundle:nil] forCellWithReuseIdentifier:@"ShopGoodsCell"];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ShopGoodsCell_Row" bundle:nil] forCellWithReuseIdentifier:@"ShopGoodsCell_Row"];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ShopHeaderView" bundle:nil] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"ShopHeaderView"];
    
    [self fetch_data];
}

-(void)fetch_data{
    [OkHttp GET:@"shop/shop_info" parameters:@{@"shop_id":self.shop_id} success:^(id  _Nonnull json) {
        
        self.shop_dic = json[@"data"];
        self.navi_label.text = self.shop_dic[@"name"];
        
        [self.collectionview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView{
    if (self.shop_dic == nil) {
        return 0;
    }
    return 2;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    
    if (section == 0) {
        return 1;
    }
    NSArray *goods_list = self.shop_dic[@"goods_list"];
    
    return goods_list.count;
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section{
    
    if (section == 0) {
        return CGSizeZero;
    }
    return CGSizeMake(collectionView.frame.size.width, 50);
}

-(UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath{
    
    if ([kind isEqualToString:UICollectionElementKindSectionFooter] || indexPath.section == 0) {
        return nil;
    }
    ShopHeaderView *view = [collectionView dequeueReusableSupplementaryViewOfKind:kind withReuseIdentifier:@"ShopHeaderView" forIndexPath:indexPath];
    view.shop_dic = self.shop_dic;
    return view;
}

-(UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section{
    
    if (section == 0) {
        return UIEdgeInsetsZero;
    }
    return UIEdgeInsetsMake(10, 15, 20, 15);
}

-(CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section{
    
    return 8;
}

-(CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section{
    
    return 8;
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)layout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;

    if (indexPath.section == 0) {
        return CGSizeMake(width, 440);
    }
    else{
        CGFloat itemSpacing = [self collectionView:collectionView layout:layout minimumInteritemSpacingForSectionAtIndex:0];
        UIEdgeInsets inset = [self collectionView:collectionView layout:layout insetForSectionAtIndex:1];
        
        CGFloat item_Width = (width - inset.left - inset.right - itemSpacing)/2;
        
        return CGSizeMake(item_Width, 200);
    }
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        ShopBannerCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ShopBannerCell" forIndexPath:indexPath];
        
        [cell fill_view:self.shop_dic];
        
        return cell;
    }
    else{
        ShopGoodsCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ShopGoodsCell" forIndexPath:indexPath];
        
        NSArray *goods_list = self.shop_dic[@"goods_list"];
        NSDictionary *dic = goods_list[indexPath.row];
        
        [cell fill_view:dic];
        return cell;
    }
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 1) {
        
        NSArray *goods_list = self.shop_dic[@"goods_list"];
        NSDictionary *dic = goods_list[indexPath.row];
        
        GoodsDetailController *vc = [[GoodsDetailController alloc]init];
        vc.goods_id = dic[@"goods_id"];
        [self.navigationController pushViewController:vc animated:YES];
    }
}

-(void)scrollViewDidScroll:(UIScrollView *)scrollView{
    CGFloat y = scrollView.contentOffset.y;

    CGFloat alpha = (y - 120 - 10)/10.0;
    self.navi_view.alpha = alpha;
    
}

- (IBAction)dismissVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
    [self dismissViewControllerAnimated:YES completion:nil];
}
@end
