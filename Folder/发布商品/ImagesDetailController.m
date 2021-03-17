//
//  ImagesDetailController.m
//  Folder
//
//  Created by chen on 2021/2/23.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "ImagesDetailController.h"
#import "HttpClient.h"
#import "ImageCollectionCell.h"
#import "AlignLeftFlowLayout.h"
#import "ImagePreview.h"
#import "GoodsInfoPopView.h"

@interface ImagesDetailController ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;

@property (nonatomic, strong) NSDictionary *goods_dic;

@property (nonatomic, strong) GoodsInfoPopView *pop_view;
@end

@implementation ImagesDetailController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ImageCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"ImageCollectionCell"];
    
    AlignLeftFlowLayout *layout = [[AlignLeftFlowLayout alloc]init];
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    
    layout.minimumLineSpacing = 2;
    layout.minimumInteritemSpacing = 2;
    layout.sectionInset = UIEdgeInsetsZero;
    CGFloat item_width = (width - layout.sectionInset.left - layout.sectionInset.right - layout.minimumInteritemSpacing )/2;
    layout.itemSize = CGSizeMake(item_width, item_width);
    
    self.collectionview.collectionViewLayout = layout;
    
    _pop_view = [[UINib nibWithNibName:@"GoodsInfoPopView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    
    _pop_view.frame = CGRectMake(0, 64, UIScreen.mainScreen.bounds.size.width, 667-64);
    
    
    [self fetch_data];
}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    
    [self.view addSubview:_pop_view];

}

-(void)fetch_data{
    [HttpClient GET:@"shop/goods_detail" parameters:@{@"goods_id":self.goods_id} success:^(id  _Nonnull json) {
        
        self.goods_dic = json[@"data"];
         
        [self.collectionview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    NSArray *banner_list = self.goods_dic[@"banner_list"];
    
    return banner_list.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    ImageCollectionCell *cell=[collectionView dequeueReusableCellWithReuseIdentifier:@"ImageCollectionCell" forIndexPath:indexPath];
    
    NSArray *banner_list = self.goods_dic[@"banner_list"];
    NSDictionary *dic = banner_list[indexPath.row];
    [cell.image_view sd_setImageWithURL:[NSURL URLWithString:dic[@"image_large"]]];
    
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSArray *banner_list = self.goods_dic[@"banner_list"];
    UICollectionViewCell *cell = [collectionView cellForItemAtIndexPath:indexPath];
    
    CGRect cellFrame = [self.view convertRect:cell.frame fromView:cell];
    
    ImagePreview *preview_view = [ImagePreview show_with_array:banner_list animateFrame:cellFrame];
    preview_view.superCollectionview = self.collectionview;
    preview_view.index = indexPath.row;
}

-(GoodsInfoPopView *)pop_view{
    if (_pop_view == nil) {
        _pop_view = [[UINib nibWithNibName:@"GoodsInfoPopView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
        
        _pop_view.frame = CGRectMake(0, 110, UIScreen.mainScreen.bounds.size.width, 222);
    }
    return _pop_view;
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}

@end
