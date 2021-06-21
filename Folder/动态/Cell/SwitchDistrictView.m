//
//  SwitchDistrictView.m
//  Folder
//
//  Created by chen on 2020/5/7.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "SwitchDistrictView.h"
#import "LabelCollectionCell.h"

@interface SwitchDistrictView ()<UICollectionViewDataSource,UICollectionViewDelegate>

@property (weak, nonatomic) IBOutlet UIButton *city_btn;
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (weak, nonatomic) IBOutlet UIView *main_view;

@end

@implementation SwitchDistrictView
 
-(void)awakeFromNib{
    [super awakeFromNib];
     
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc]init];
    
    layout.sectionInset = UIEdgeInsetsMake(10, 15, 10, 15);
    layout.minimumLineSpacing = 10;
    layout.minimumInteritemSpacing = 10;
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    CGFloat item_width = (width - layout.sectionInset.left - layout.sectionInset.right - layout.minimumInteritemSpacing * 2)/3;
    layout.itemSize = CGSizeMake(item_width, 40);
    self.collectionview.collectionViewLayout = layout;
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"LabelCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"LabelCollectionCell"];
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return 10;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    LabelCollectionCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"LabelCollectionCell" forIndexPath:indexPath];
    
    cell.text_label.text = [NSString stringWithFormat:@"%zd",indexPath.row];
    
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    [self hideAnimated];
}

-(void)showAnimated{
    
    CGFloat height = self.main_view.frame.size.height;
    
    self.main_view.transform = CGAffineTransformMakeTranslation(0, -height);
    self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0];
    
    [UIView animateWithDuration:0.3 animations:^{
        self.main_view.transform = CGAffineTransformIdentity;
        self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.50];
    }];
}

-(void)hideAnimated{
    
    CGFloat height = self.main_view.frame.size.height;
    
    [UIView animateWithDuration:0.3 animations:^{
        self.main_view.transform = CGAffineTransformMakeTranslation(0, -height);
        self.backgroundColor = [UIColor clearColor];
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
        self.main_view.transform = CGAffineTransformIdentity;
    }];
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self hideAnimated];
}

@end
