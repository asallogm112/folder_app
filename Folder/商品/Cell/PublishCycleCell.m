//
//  PublishCycleCell.m
//  Folder
//
//  Created by chen on 2021/1/21.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "PublishCycleCell.h"
#import "ImageCollectionCell.h"
#import "AlignLeftFlowLayout.h"
#import "AssetAlbumModel.h"
#import "ImagePreview.h"

@interface PublishCycleCell ()<UICollectionViewDataSource,UICollectionViewDelegate>

@property (weak, nonatomic) IBOutlet NSLayoutConstraint *height_constraint;
@end

@implementation PublishCycleCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]initWithTarget:self action:@selector(longPress:)];

    [self.collectionview addGestureRecognizer:longPress];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ImageCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"ImageCollectionCell"];
}

-(void)setNumberOfItems:(NSInteger)numberOfItems{
    
    if (_numberOfItems == numberOfItems) {
        return;
    }
    _numberOfItems = numberOfItems;
    
    AlignLeftFlowLayout *layout = [[AlignLeftFlowLayout alloc] init];
    layout.minimumLineSpacing = 12;
    layout.minimumInteritemSpacing = 12;
    layout.sectionInset = UIEdgeInsetsMake(0, 0, 0, 0);
     
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    int item_width = (width - layout.sectionInset.left - layout.sectionInset.right - layout.minimumInteritemSpacing * 2 - 15 * 2)/3.0;
    
    layout.itemSize = CGSizeMake(item_width, item_width);
    
    self.collectionview.collectionViewLayout = layout;
    
    NSInteger lines = ceilf(numberOfItems / 3.0);
    
    self.height_constraint.constant = item_width * lines + layout.minimumInteritemSpacing * (lines - 1);
    
    [self.collectionview reloadData];
}

-(void)setDataSource:(NSMutableArray *)dataSource{
    _dataSource = dataSource;
    [self.collectionview reloadData];
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return self.numberOfItems;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
     
    ImageCollectionCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ImageCollectionCell" forIndexPath:indexPath];
      
    if (self.dataSource.count > indexPath.row) {
        
        id model = self.dataSource[indexPath.row];
        if ([model isKindOfClass:[AssetPhotoModel class]]) {
            
            cell.image_view.image = ((AssetPhotoModel *)model).bigImage;
        }else if ([model isKindOfClass:[NSDictionary class]]) {
            
            [cell.image_view sd_setImageWithURL:[NSURL URLWithString:model[@"image_url_large"]]];
        }
    }else{
        cell.image_view.image = [UIImage imageNamed:@"post_add"];
    }
    
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (self.dataSource.count > indexPath.row) {
        UICollectionViewCell *cell = [collectionView cellForItemAtIndexPath:indexPath];
         
        UIView *view = UIApplication.sharedApplication.keyWindow;
        CGRect frame = [view convertRect:cell.frame fromView:self.collectionview];
        
        ImagePreview *preview = [ImagePreview showImageDicArray:self.dataSource originalAnimationFrame:frame index:indexPath.row];
        preview.superCollectionview = collectionView;
        
    }else if (self.delegate && [self.delegate respondsToSelector:@selector(collectionView:didSelectItemAtIndexPath:)]) {
        [self.delegate collectionView:collectionView didSelectItemAtIndexPath:indexPath];
    }
}

- (BOOL)collectionView:(UICollectionView *)collectionView canMoveItemAtIndexPath:(NSIndexPath *)indexPath {
    
    if (self.dataSource.count > indexPath.row) {
        return YES;
    }
    return NO;
}

-(void)collectionView:(UICollectionView *)collectionView moveItemAtIndexPath:(NSIndexPath *)sourceIndexPath toIndexPath:(NSIndexPath *)destinationIndexPath{
   
    if (destinationIndexPath.row >= self.dataSource.count) {
        return;
    }
    id src = [self.dataSource objectAtIndex:sourceIndexPath.row];
    [self.dataSource removeObject:src];
    
    [self.dataSource insertObject:src atIndex:destinationIndexPath.row];
    [self.collectionview reloadData];
}

-(void)longPress:(UIGestureRecognizer *)gesture{
    UIGestureRecognizerState state = gesture.state;
    
    if (state == UIGestureRecognizerStateBegan) {
        
        NSIndexPath *indexPath = [self.collectionview indexPathForItemAtPoint:[gesture locationInView:self.collectionview]];
        [self.collectionview beginInteractiveMovementForItemAtIndexPath:indexPath];
        
    }else if (state == UIGestureRecognizerStateChanged){
        
        CGPoint point = [gesture locationInView:self.collectionview];
        [self.collectionview updateInteractiveMovementTargetPosition:point];
        
    }else if (state == UIGestureRecognizerStateEnded){
        NSIndexPath *indexPath = [self.collectionview indexPathForItemAtPoint:[gesture locationInView:self.collectionview]];
        if (indexPath.row >= self.dataSource.count) {
            [self.collectionview cancelInteractiveMovement];
        }else{
            [self.collectionview endInteractiveMovement];
        }
    }else{
        [self.collectionview cancelInteractiveMovement];
    }
}

@end
