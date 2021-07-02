//
//  ShopNameCell.m
//  Folder
//
//  Created by chen on 2020/3/30.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "ShopNameCell.h"
#import "ImageCollectionCell.h"
#import <SDWebImage.h>
#import "Utils.h"


@interface ShopNameCell()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;


@end

@implementation ShopNameCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ImageCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"ImageCollectionCell"];
    
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc]init];
    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    layout.minimumLineSpacing = 0;
    layout.minimumInteritemSpacing = 0;
    self.collectionview.collectionViewLayout = layout;
}

-(void)setDataSource:(NSArray *)dataSource{
    _dataSource = dataSource;
    [self.collectionview reloadData];
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    
    return CGSizeMake(width, CGRectGetHeight(collectionView.frame));
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    
    return self.dataSource.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    ImageCollectionCell *cell=[collectionView dequeueReusableCellWithReuseIdentifier:@"ImageCollectionCell" forIndexPath:indexPath];
    
    NSDictionary *dic = self.dataSource[indexPath.row];
    
    NSString *url = @"";
    if (dic[@"image_url"]) {
        url = dic[@"image_url"];
    }else if (dic[@"image_url_large"]){
        url = dic[@"image_url_large"];
    }else if (dic[@"image_url_small"]){
        url = dic[@"image_url_small"];
    }
    [cell.image_view sd_setImageWithURL:[NSURL URLWithString:url]];
     
    cell.image_view.backgroundColor = [Utils hexColor:@"0x222222"];
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    if (self.delegate && [self.delegate respondsToSelector:@selector(collectionView:didSelectItemAtIndexPath:)]) {
        [self.delegate collectionView:collectionView didSelectItemAtIndexPath:indexPath];
    }
}


- (IBAction)follow:(id)sender {
}

- (IBAction)sendMsg:(id)sender {
}

- (IBAction)moments:(id)sender {
}

@end
