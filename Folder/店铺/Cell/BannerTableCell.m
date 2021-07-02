//
//  BannerTableCell.m
//  Folder
//
//  Created by chen on 2020/4/23.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "BannerTableCell.h"
#import "ImageCollectionCell.h"
#import "AssetAlbumModel.h"

@interface BannerTableCell ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;

@end
@implementation BannerTableCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc]init];
    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    layout.minimumLineSpacing = 0;
    layout.minimumInteritemSpacing = 0;
    self.collectionview.collectionViewLayout = layout;
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ImageCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"ImageCollectionCell"];
}

-(void)setDataSource:(NSArray *)dataSource{
    _dataSource = dataSource;
    [self.collectionview reloadData];
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    return CGSizeMake(UIScreen.mainScreen.bounds.size.width, CGRectGetHeight(collectionView.frame));
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return self.dataSource.count > 0 ? self.dataSource.count : 1;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    ImageCollectionCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ImageCollectionCell" forIndexPath:indexPath];
    
    if (self.dataSource.count) {
        AssetPhotoModel *photo = self.dataSource[indexPath.row];
        if ([photo isKindOfClass:[NSDictionary class]]) {
            NSDictionary *model = (NSDictionary *)photo;
            [cell.image_view sd_setImageWithURL:[NSURL URLWithString:model[@"image_url_large"]]];
        }else{
            cell.image_view.image = photo.bigImage;
        }
    }else{
        cell.image_view.image = [UIImage imageNamed:@"post_add"];
    }
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    if (self.delegate && [self.delegate respondsToSelector:@selector(collectionView:didSelectItemAtIndexPath:)]) {
        id collectionView = nil;
        [self.delegate collectionView:collectionView didSelectItemAtIndexPath:indexPath];
    }
}

@end
