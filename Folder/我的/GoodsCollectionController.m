//
//  GoodsCollectionController.m
//  Folder
//
//  Created by chen on 2021/5/19.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "GoodsCollectionController.h"

#import "GoodsDetailController.h"
#import "ImagesDetailController.h"
#import "VideoDetailController.h"
#import "HttpClient.h"
#import "ShopGoodsCell.h"

@interface GoodsCollectionController ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (strong, nonatomic) NSMutableArray *dataArray;
@end

@implementation GoodsCollectionController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ShopGoodsCell" bundle:nil] forCellWithReuseIdentifier:@"ShopGoodsCell"];
    
    CGFloat screen_width = UIScreen.mainScreen.bounds.size.width;
    
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc]init];
    
    layout.minimumLineSpacing = 10;
    layout.minimumInteritemSpacing = 10;
    layout.sectionInset = UIEdgeInsetsMake(10, 15, 10, 15);

    CGFloat item_width = (screen_width - layout.sectionInset.left - layout.sectionInset.right - layout.minimumInteritemSpacing) / 2 ;
    CGFloat item_height = item_width * 3/4 + 8 + 30 + 8 + 21 + 8;//img + pad:8 + title:30 + pad:8 + price:21 + pad:8
    
    layout.itemSize = CGSizeMake(item_width, item_height);
    self.collectionview.collectionViewLayout = layout;
    
    [self fetch_data];
}

-(void)fetch_data{
    
    [HttpClient GET:@"user/collection_list" parameters:@{} success:^(id  _Nonnull json) {
        
        NSArray *data = json[@"data"];
        [self.dataArray addObjectsFromArray:data];
        [self.collectionview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return self.dataArray.count;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = _dataArray[indexPath.row];
    
    ShopGoodsCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ShopGoodsCell" forIndexPath:indexPath];
    
    [cell fill_view:dic];
    
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = self.dataArray[indexPath.row];
    NSDictionary *goods_dic = dic[@"goods"];
    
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
