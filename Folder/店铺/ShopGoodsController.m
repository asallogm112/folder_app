//
//  ShopGoodsController.m
//  Folder
//
//  Created by chen on 2022/3/17.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "ShopGoodsController.h"
#import "ShopGoodsCell.h"
#import "HttpClient.h"
#import "AlignLeftFlowLayout.h"

#import "ImagesDetailController.h"
#import "VideoDetailController.h"
#import "GoodsDetailController.h"

@interface ShopGoodsController ()<UICollectionViewDataSource,UICollectionViewDelegate>

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (nonatomic, strong) NSMutableArray *dataArray;
@end

@implementation ShopGoodsController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ShopGoodsCell" bundle:nil] forCellWithReuseIdentifier:@"ShopGoodsCell"];
    
    AlignLeftFlowLayout *layout = [[AlignLeftFlowLayout alloc]init];
    layout.minimumLineSpacing = 10;
    layout.minimumInteritemSpacing = 10;
    self.collectionview.collectionViewLayout = layout;
    
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    if (self.dataArray.count == 0) {
        [self fetch_data];
    }
}

-(void)fetch_data{
    
    [HttpClient GET:@"shop/shop_goods" parameters:@{@"shop_id":self.shop_id} success:^(id  _Nonnull json) {
            
        NSArray *data = json[@"data"];
        
        [self.dataArray addObjectsFromArray:data];
        [self.collectionview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
            
    }];
}

-(UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section{
    
    return UIEdgeInsetsMake(0, 20, 20, 20);
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    CGFloat screen_width = UIScreen.mainScreen.bounds.size.width;
    
    UICollectionViewFlowLayout *layout = (id)self.collectionview.collectionViewLayout;
    UIEdgeInsets sectionInset = [self collectionView:self.collectionview layout:layout insetForSectionAtIndex:indexPath.section];

    CGFloat item_width = (screen_width - sectionInset.left - sectionInset.right - layout.minimumInteritemSpacing) / 2 ;
    CGFloat item_height = item_width * 3/4 + 8 + 30 + 8 + 21 + 8;//img + pad:8 + title:30 + pad:8 + price:21 + pad:8
    return CGSizeMake(item_width, item_height);
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    
    return self.dataArray.count;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = self.dataArray[indexPath.row];
    
    ShopGoodsCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ShopGoodsCell" forIndexPath:indexPath];
    
    [cell fill_view:dic];
    
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *goods_dic = self.dataArray[indexPath.row];
    
    //detail vc type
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

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    
    [self.view endEditing:YES];
}

-(NSMutableArray *)dataArray{
    if (_dataArray == nil) {
        _dataArray = [NSMutableArray new];
    }
    return _dataArray;
}

@end
