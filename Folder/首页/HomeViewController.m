//
//  HomeViewController.m
//  Nearby
//
//  Created by chen on 2020/3/16.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "HomeViewController.h"
#import "BannerCollectionCell.h"
#import "HomeNavigateCell.h"
#import "HomeCatalogCell.h"
#import "HttpClient.h"
#import "HomeHeaderView.h"
#import <SDWebImage.h>
#import "Toast.h"
#import "CreateShopController.h"
#import "InteractiveNavigationController.h"
#import "SearchViewController.h"

@interface HomeViewController ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (weak, nonatomic) IBOutlet UIView *navi_view;

@property (nonatomic, strong) NSDictionary *datasource;
@end

@implementation HomeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"BannerCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"BannerCollectionCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"HomeNavigateCell" bundle:nil] forCellWithReuseIdentifier:@"HomeNavigateCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"HomeCatalogCell" bundle:nil] forCellWithReuseIdentifier:@"HomeCatalogCell"];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"HomeHeaderView" bundle:nil] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"HomeHeaderView"];
      
}

-(void)viewWillAppear:(BOOL)animated{
    [self fetch_data];
}

-(void)fetch_data{
    [HttpClient GET:@"home" parameters:nil success:^(id json) {
        
        self.datasource = json[@"data"];
        [self.collectionview reloadData];
        
    } failure:^(NSError * _Nonnull error) { 
    }];
}

-(UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath{
    
    if ([kind isEqualToString:UICollectionElementKindSectionHeader]) {
        
        HomeHeaderView *view=[collectionView dequeueReusableSupplementaryViewOfKind:kind withReuseIdentifier:@"HomeHeaderView" forIndexPath:indexPath];
        
        if (indexPath.section == 2) {
            view.title_label.text = @"目录分类";
        }else{
            view.title_label.text = @"";
        }
        
        return view;
    }
    return nil;
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section{
    if (section == 0 || section == 1) {
        return CGSizeZero;
    }
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    return CGSizeMake(width, 40);
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    NSInteger section = indexPath.section;
    
    if (section == 0) {
        return CGSizeMake(width, 200);
    }else if (section == 1){
        return CGSizeMake(width, 10 + 24 + 20 + 18 + 20);
    }else{
        return CGSizeMake((width - 40 - 15) / 2, width / 2);
    }
}

-(UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section{
    if (section == 0) {
        return UIEdgeInsetsZero;
    }
    return UIEdgeInsetsMake(0, 20, 20, 20);
}
 

-(CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section{ //上下间距
    return 10;
}

-(CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section{ //左右间距
    return 15;
}

-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView{
    if (!self.datasource || !self.datasource.allKeys.count) {
        return 0;
    }
    return 3;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
     
    if (section == 2) { // 文件夹目录
        NSArray *catalogs = self.datasource[@"catalog_list"];
        return catalogs.count;
    }
    return 1;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    NSInteger section = indexPath.section;
    NSInteger row = indexPath.row;
    
    if (section == 0) {
        
        BannerCollectionCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"BannerCollectionCell" forIndexPath:indexPath];
        NSArray *banner_list = self.datasource[@"banner_list"];
        cell.dataSource = banner_list;
        
        return cell;
    }else if (section == 1){
        
        NSArray *navigate_list = self.datasource[@"navigate_list"];
        HomeNavigateCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"HomeNavigateCell" forIndexPath:indexPath];

        cell.data_array = navigate_list;
        cell.delegate = self;
        return cell;
    }else{
        NSArray *catalog_list = self.datasource[@"catalog_list"];
        NSDictionary *model = catalog_list[row];
        
        HomeCatalogCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"HomeCatalogCell" forIndexPath:indexPath];
        
        NSString *base = @"iVBORw0KGgoAAAANSUhEUgAAAAUAAAADCAIAAADUVFKvAAAAO0lEQVQIHQEwAM//AdKfYvj/B7PI5jEmH/7v1QHDp4IE8+UE8dePuv8E+OABqoZhAwAC1dDEHfsK3AH3klQaGzvofS0AAAAASUVORK5CYII=";
        
        NSData *data = [[NSData alloc]initWithBase64EncodedString:base options:0];
         
        UIImage *image = [UIImage imageWithData:data];
        
        [cell.image_view sd_setImageWithURL:[NSURL URLWithString:@"https://p3.douyinpic.com/tos-cn-p-0015/31e754d089054255ad232918b255966f_1588741628~tplv-dy-resize-origshort-autoq-75:248.awebp?from=4257465056_large&s=PackSourceEnum_PUBLISH&se=false&sh=&sc=dynamic_cover&l=2021052114365101013112522619BEB2BD&biz_tag="] placeholderImage:image];
        
        cell.title_label.text = model[@"title"];
        
        return cell;
    }
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{

    if (indexPath.section == 1) {
        NSArray *navigates = self.datasource[@"navigate_list"];
        NSDictionary *model = navigates[indexPath.row];
        
        if ([model[@"type"] integerValue]== 1) { //城市
            [Toast showInView:self.view];
        }
        else if ([model[@"type"] integerValue]== 2) { //搜索
            
            [self doSearch:nil];
        }
        else if ([model[@"type"] integerValue]== 3) { //扫一扫
            
        }
        else if ([model[@"type"] integerValue]== 4) { //意见反馈
            
            
        }
        else if ([model[@"type"] integerValue]== 5) { //新版本更新
            
            
        }
        else if ([model[@"type"] integerValue]== 6) { //店铺入驻
            
            CreateShopController *vc = [[CreateShopController alloc]init];
            [self.navigationController pushViewController:vc animated:YES];
        }
        else if ([model[@"type"] integerValue]== 7) { //关于我们
            
        }else{
            [Toast showWithText:model[@"extra"] inView:self.view];
        }
    }
}
 

-(void)scrollViewDidScroll:(UIScrollView *)scrollView{
    CGFloat y = scrollView.contentOffset.y;
    
    CGFloat alpha = (y - 190)/10.0;
    self.navi_view.alpha = alpha;
}

- (IBAction)doSearch:(id)sender {
    SearchViewController *vc = [[SearchViewController alloc]init];
    [self.navigationController pushViewController:vc animated:NO];
}

@end
