//
//  MeViewController.m
//  Nearby
//
//  Created by chen on 2020/3/16.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "MeViewController.h"
#import "MeHeaderCell.h"
#import "MeImageTextCell.h"
#import "AlignLeftFlowLayout.h"

@interface MeViewController ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>
   
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;

@end

@implementation MeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
     
    
//    @"https://realsee.com/lianjia/vdrj5DR6qdXDq8Oe/kRmPjrQJyQoAIAIMhATnO6DHDJ9xnKB7/?isnewimsdk=100"; //gallery
//    vr = @"https://vr.realsee.cn/vr/K8xbMyPd8b73A62d/k8GnqRzSOhBx9rYyEyy2saF4yAlZfbLV/"; //door
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"MeHeaderCell" bundle:nil] forCellWithReuseIdentifier:@"MeHeaderCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"MeImageTextCell" bundle:nil] forCellWithReuseIdentifier:@"MeImageTextCell"];

    AlignLeftFlowLayout *layout = [[AlignLeftFlowLayout alloc]init];
    layout.minimumLineSpacing = 0;
    layout.minimumInteritemSpacing = 0;
    layout.sectionInset = UIEdgeInsetsMake(0, 0, 10, 0);
    self.collectionview.collectionViewLayout = layout;
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    CGFloat screen_width = UIScreen.mainScreen.bounds.size.width;
    
    if (indexPath.section == 0) {
        
        return CGSizeMake(screen_width, 160);
        
    }else if (indexPath.section == 1) {
        
        return CGSizeMake(screen_width / 4, 10 + 34 + 5 + 18 + 10);
        
    }else if (indexPath.section == 2) {
        
        return CGSizeMake(screen_width / 4, 10 + 34 + 5 + 18 + 10);
    }
    return CGSizeZero;
}

-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView{
    return 3;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    if (section == 0) { //header
        return 1;
    }
    return 8;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        
        MeHeaderCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"MeHeaderCell" forIndexPath:indexPath];
        
        return cell;
    }else if (indexPath.section == 1){
        
        MeImageTextCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"MeImageTextCell" forIndexPath:indexPath];
        
        if (indexPath.row % 2 == 0) {
            cell.image_icon.image = [UIImage imageNamed:@"me_img_txt_photo"];
            cell.label_text.text = @"我的相册";
        }else{
            cell.image_icon.image = [UIImage imageNamed:@"me_img_txt_praise"];
            cell.label_text.text = @"我的点赞";
        }
        
        return cell;
    }else if (indexPath.section == 2){
        
        MeImageTextCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"MeImageTextCell" forIndexPath:indexPath];
        
        if (indexPath.row % 2 == 0) {
            cell.image_icon.image = [UIImage imageNamed:@"me_img_txt_photo"];
            cell.label_text.text = @"我的相册";
        }else{
            cell.image_icon.image = [UIImage imageNamed:@"me_img_txt_praise"];
            cell.label_text.text = @"我的点赞";
        }
        
        return cell;
    }
    return [UICollectionViewCell new];
}

@end
