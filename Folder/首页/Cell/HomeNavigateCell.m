//
//  HomeNavigateCell.m
//  Nearby
//
//  Created by chen on 2020/3/23.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "HomeNavigateCell.h"
#import "HomeNavigateSubCell.h"
#import <SDWebImage.h>
#import "Utils.h"

@interface HomeNavigateCell ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;

@end

@implementation HomeNavigateCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"HomeNavigateSubCell" bundle:nil] forCellWithReuseIdentifier:@"HomeNavigateSubCell"];
}

-(CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section{
    return 8;
}

-(UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section{
    return UIEdgeInsetsMake(0, 20, 0, 20);
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    NSDictionary *model=self.data_array[indexPath.row];
    
    NSString *title = model[@"title"];
    CGSize size = [title sizeWithAttributes:@{NSFontAttributeName:[UIFont systemFontOfSize:15]}];
     
    CGFloat width = size.width+16;
    if (width < 60) {
        width = 60;
    }
    
    return CGSizeMake(width, 10+24+20+18);
}

-(void)setData_array:(NSArray *)data_array{
    _data_array = data_array;
    [self.collectionview reloadData];
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return self.data_array.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = self.data_array[indexPath.row];
    
    HomeNavigateSubCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"HomeNavigateSubCell" forIndexPath:indexPath];
    
    cell.title_label.text = dic[@"title"];
//    cell.title_label.textColor = [Utils hexColor:dic[@"font_color"]];
    
    [cell.image_view sd_setImageWithURL:[NSURL URLWithString:dic[@"image_url"]]];
    
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    if (self.delegate && [self.delegate respondsToSelector:@selector(collectionView:didSelectItemAtIndexPath:)]) {
        [self.delegate collectionView:collectionView didSelectItemAtIndexPath:[NSIndexPath indexPathForRow:indexPath.row inSection:1]];
    }
}


@end
