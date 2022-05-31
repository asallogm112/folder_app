//
//  StepImageUploadController.m
//  Folder
//
//  Created by chen on 2022/4/19.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "StepImageUploadController.h"
#import "ImageCollectionCell.h"
#import "ImageSpacingCollectionCell.h"
#import "PhotoPickerController.h"
#import "SceneSectionHeaderView.h"
#import "SectionFooterLineView.h"
#import "HttpClient.h"
#import "ImagePreview.h"
#import "Utils.h"

@interface StepImageUploadController ()<UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;

@property (nonatomic, strong) NSMutableDictionary *photo_dic;

@end

@implementation StepImageUploadController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.photo_dic = [NSMutableDictionary new];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"ImageSpacingCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"ImageSpacingCollectionCell"];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"SceneSectionHeaderView" bundle:nil] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"SceneSectionHeaderView"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"SectionFooterLineView" bundle:nil] forSupplementaryViewOfKind:UICollectionElementKindSectionFooter withReuseIdentifier:@"SectionFooterLineView"];
}

-(void)setSection_list:(NSArray *)section_list{
    _section_list = section_list;
    [self.collectionview reloadData];
}

-(void)fetch_data{ //用于图片上传完, 再次加载
    
    [HttpClient GET:self.update_api parameters:nil success:^(id  _Nonnull json) {
        
        self.section_list = json[@"data"][@"image_section_list"];
        [self.collectionview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section{
    
    return 10;
}

-(CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section{
    
    return 10;
}

-(UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section{
    
    return UIEdgeInsetsMake(10, 15, 10, 15);
}

-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView{
    
    return self.section_list.count;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    NSDictionary *dic = self.section_list[section];
    
    NSArray *image_list = dic[@"image_list"];
    
    if ([dic[@"max_select_count"] intValue] - image_list.count > 0) {
        return image_list.count + 1;
    }
    else{
        return image_list.count;
    }
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section{
    
    return CGSizeMake(collectionView.frame.size.width, 85);
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForFooterInSection:(NSInteger)section{

    return CGSizeMake(collectionView.frame.size.width, 20);
}

-(UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath{
    
    if ([kind isEqualToString:UICollectionElementKindSectionHeader]) {
        SceneSectionHeaderView *view = [collectionView dequeueReusableSupplementaryViewOfKind:kind withReuseIdentifier:@"SceneSectionHeaderView" forIndexPath:indexPath];
        
        NSDictionary *dic = self.section_list[indexPath.section];
        
        view.title_label.text = dic[@"title"];
        
        view.required_label.text = dic[@"required_title"];

        if (dic[@"required_color"]) {
            view.required_label.textColor = [Utils hexColor:dic[@"required_color"]];
        }
        
        return view;
    }else{
        SectionFooterLineView *view = [collectionView dequeueReusableSupplementaryViewOfKind:kind withReuseIdentifier:@"SectionFooterLineView" forIndexPath:indexPath];
        
        return view;
    }
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    CGFloat width = collectionView.frame.size.width;
    width = (width - 15*2 - 10) /2;
    
    return CGSizeMake(width, width * 3 / 4);
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    ImageSpacingCollectionCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ImageSpacingCollectionCell" forIndexPath:indexPath];
    
    cell.indicator_view.hidden = YES;
    NSDictionary *dic = self.section_list[indexPath.section];
    NSArray *image_list = dic[@"image_list"];
    
    if (indexPath.row == image_list.count) {
        cell.image_view.image = [UIImage imageNamed:@"post_add"];
    }
    else{
        
        NSDictionary *image_dic = image_list[indexPath.row];
        
        if ([image_dic isKindOfClass:[AssetPhotoModel class]]) {
            cell.image_view.image = ((AssetPhotoModel *)image_dic).bigImage;
            cell.indicator_view.hidden = NO;
        }
        else if ([image_dic isKindOfClass:[NSDictionary class]]) {
            [cell.image_view sd_setImageWithURL:[NSURL URLWithString:image_dic[@"image_url_small"]]];
        }
    }
    
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = self.section_list[indexPath.section];

    NSArray *image_list = dic[@"image_list"];
    if (indexPath.row < image_list.count) { //点击图片 preview
        
        UICollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ImageSpacingCollectionCell" forIndexPath:indexPath];
        
        CGRect frame = [self.view convertRect:cell.frame fromView:collectionView];
        
        ImagePreview *view = [ImagePreview showWithArray:image_list originalAnimationFrame:frame index:indexPath.row];
        view.superCollectionview = self.collectionview;
        return;
    }
    
    PhotoPickerController *vc = [[PhotoPickerController alloc]init];
    vc.max_select_count = [dic[@"max_select_count"] intValue] - image_list.count;
    
    vc.pickCompletion = ^(NSArray<AssetPhotoModel *> *photoArray) {
        
        NSMutableArray *image_list = dic[@"image_list"];
        
        [image_list addObjectsFromArray:photoArray];
        
        [self.collectionview reloadData];
        
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            [HttpClient uploadAssetImages:photoArray directory:@"test" image_id:dic[@"image_id"] success:^(NSArray * _Nonnull imageDicArray) {
                
                
                [HttpClient POST:@"image/upload_images" parameters:@{@"body":imageDicArray} success:^(id  _Nonnull json) {
                    
                    [self fetch_data];
                    
                } failure:^(NSError * _Nonnull error) {
                    
                }];
                
            } failure:^(NSError * _Nonnull error) {
                
            }];
        });
    };
    
    [self presentViewController:vc animated:YES completion:nil];
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}

@end
