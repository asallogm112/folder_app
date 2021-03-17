//
//  GoodsInfoTagsCell.m
//  Folder
//
//  Created by chen on 2021/3/9.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "GoodsInfoTagsCell.h"
#import "LabelCollectionCell.h"

@interface GoodsInfoTagsCell ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;

@end

@implementation GoodsInfoTagsCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"LabelCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"LabelCollectionCell"];
    
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc]init];
    
    layout.minimumInteritemSpacing = 5;
    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    
    self.collectionview.collectionViewLayout = layout;
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    CGSize size = [@"慢200减50" sizeWithAttributes:@{NSFontAttributeName:[UIFont systemFontOfSize:11]}];
    return CGSizeMake(size.width + 8 * 2, size.height + 5 * 2);
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    
    return 11;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    LabelCollectionCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"LabelCollectionCell" forIndexPath:indexPath];
     
    cell.text_label.text = @"满200减50";
    cell.text_label.font = [UIFont systemFontOfSize:11];
    
    cell.bg_view.layer.borderColor = [UIColor redColor].CGColor;
    cell.text_label.textColor = [UIColor redColor];
    cell.bg_view.layer.borderWidth = 0.5;
    
    return cell;
}
@end
