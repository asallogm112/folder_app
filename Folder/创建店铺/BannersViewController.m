//
//  BannersViewController.m
//  Folder
//
//  Created by chen on 2020/4/15.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "BannersViewController.h"
#import "ImageCollectionCell.h"
#import "AlignLeftFlowLayout.h"
#import "ImagePreview.h"

@interface BannersViewController ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;

@end

@implementation BannersViewController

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
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return self.bannerArray.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    ImageCollectionCell *cell=[collectionView dequeueReusableCellWithReuseIdentifier:@"ImageCollectionCell" forIndexPath:indexPath];
    
    NSDictionary *dic = self.bannerArray[indexPath.row];
    [cell.image_view sd_setImageWithURL:[NSURL URLWithString:dic[@"image_large"]]];
    
    return cell;
}


-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    UICollectionViewCell *cell = [collectionView cellForItemAtIndexPath:indexPath];
    
    CGRect cellFrame = [self.view convertRect:cell.frame fromView:cell];
    
    ImagePreview *preview_view = [ImagePreview show_with_array:self.bannerArray animateFrame:cellFrame];
    preview_view.superCollectionview = self.collectionview;
    preview_view.index = indexPath.row;
}
 
-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}

@end
