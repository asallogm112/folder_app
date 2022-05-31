//
//  ShopCategoryCell.m
//  Folder
//
//  Created by chen on 2021/1/12.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "ShopCategoryCell.h"
#import "ShopCategoryCell_Text.h"
#import "ShopCategoryCell_Image.h"
#import "AlignLeftFlowLayout.h"

@interface ShopCategoryCell ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (nonatomic, assign) CGPoint offset;
@property (nonatomic, assign) BOOL needScrollToOffset;

@end

@implementation ShopCategoryCell

- (void)awakeFromNib {
    [super awakeFromNib];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ShopCategoryCell_Image" bundle:nil] forCellWithReuseIdentifier:@"ShopCategoryCell_Image"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"ShopCategoryCell_Text" bundle:nil] forCellWithReuseIdentifier:@"ShopCategoryCell_Text"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"ImageCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"ImageCollectionCell"];
        
    AlignLeftFlowLayout *layout = [[AlignLeftFlowLayout alloc]init];
    layout.minimumLineSpacing = 10;
    layout.minimumInteritemSpacing = 10;
    layout.sectionInset = UIEdgeInsetsZero;
    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    self.collectionview.collectionViewLayout = layout;
}

-(void)setScrollDirection:(UICollectionViewScrollDirection)scrollDirection{
    AlignLeftFlowLayout *layout = (id)self.collectionview.collectionViewLayout;
    layout.scrollDirection = scrollDirection;
    [self.collectionview reloadData];
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return self.dataSource.count;
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = self.dataSource[indexPath.row];
    NSString *text = dic[@"name"];
    CGSize size = [text sizeWithAttributes:@{NSFontAttributeName : [UIFont systemFontOfSize:15]}];
    return CGSizeMake(ceilf(size.width) + 10 * 2 , ceilf(size.height) + 10 * 2);
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
      
    NSDictionary *dic = self.dataSource[indexPath.row];
    ShopCategoryCell_Text *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ShopCategoryCell_Text" forIndexPath:indexPath];
    
    cell.title_label.text = dic[@"name"];
    
    if (indexPath.row == _selectIndex) {
        
        cell.layer.borderWidth = 0;
        cell.title_label.font = [UIFont systemFontOfSize:15];
        cell.contentView.backgroundColor = [UIColor colorWithRed:255/255.0 green:126/255.0 blue:33/255.0 alpha:1]; //yellow color
    }else{
        
        cell.layer.borderWidth = 1;
        cell.title_label.font = [UIFont systemFontOfSize:15];
        cell.contentView.backgroundColor = [UIColor clearColor];
    }
    
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didEndDisplayingCell:(UICollectionViewCell *)cell forItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (self.needScrollToOffset) { //回到上个 点击 offset
        self.needScrollToOffset = NO;
        [self.collectionview setContentOffset:_offset];
    }
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    _selectIndex = indexPath.row;
    [collectionView reloadData];
    
    if (self.delegate && [self.delegate respondsToSelector:@selector(collectionView:didSelectItemAtIndexPath:)]) {
        [self.delegate collectionView:collectionView didSelectItemAtIndexPath:[NSIndexPath indexPathForRow:indexPath.row inSection:3]];//todo
    }
}

- (IBAction)pull_updown:(UIButton *)sender {
    
    AlignLeftFlowLayout *layout = (id)self.collectionview.collectionViewLayout;

    if (layout.scrollDirection == UICollectionViewScrollDirectionHorizontal) {
        _offset = self.collectionview.contentOffset;
        [sender setImage:[UIImage imageNamed:@"droplet_up_11"] forState:(UIControlStateNormal)];
    }else{
        self.needScrollToOffset = YES;
        [sender setImage:[UIImage imageNamed:@"droplet_down_11"] forState:(UIControlStateNormal)];
    }
}

@end
