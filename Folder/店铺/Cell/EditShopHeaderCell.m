//
//  EditShopHeaderCell.m
//  Folder
//
//  Created by chen on 2021/1/7.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "EditShopHeaderCell.h"
#import "ImageSpacingCollectionCell.h"
#import "AssetAlbumModel.h"

@interface EditShopHeaderCell ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;

@end

@implementation EditShopHeaderCell

- (void)awakeFromNib {
    [super awakeFromNib];
     
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc]init];
    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    layout.minimumLineSpacing = 0;
    layout.minimumInteritemSpacing = 0;
    self.collectionview.collectionViewLayout = layout;
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ImageSpacingCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"ImageSpacingCollectionCell"];
}
 
-(void)setDataSource:(NSArray *)dataSource{
    _dataSource = dataSource;
    [self.collectionview reloadData];
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return self.dataSource.count + 1;
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{

    CGSize size = collectionView.frame.size;
    return CGSizeMake(size.width, size.height);
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    ImageSpacingCollectionCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ImageSpacingCollectionCell" forIndexPath:indexPath];
    
    if (indexPath.row == 0) {
        cell.image_view.image = nil;
        return cell;
    }
    AssetPhotoModel *photo = self.dataSource[indexPath.row - 1];
    
    cell.image_view.image = photo.bigImage;
    
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    if (self.delegate && [self.delegate respondsToSelector:@selector(collectionView:didSelectItemAtIndexPath:)]) {
        [self.delegate collectionView:collectionView didSelectItemAtIndexPath:indexPath];
    }
}

@end
