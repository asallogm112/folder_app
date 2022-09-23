//
//  TabHomeViewController.m
//  Nearby
//
//  Created by chen on 2020/3/16.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "TabHomeViewController.h"
#import "BannerCollectionCell.h"
#import "HomeNavigateCell.h"
#import "HomeCatalogCell.h"
#import "OkHttp.h"
#import "HomeHeaderView.h"
#import <SDWebImage.h>
#import "Toast.h"
#import "CreateShopController.h"
#import "InteractiveNavigationController.h"
#import "SearchViewController.h"
#import "UserEntity.h"
#import "ZLCollectionViewVerticalLayout.h"
#import "HomeWaterfallCell.h"
#import "Utils.h"
#import "ApplyShopController.h"
#import "SGPlayer.h"
#import "CreateShopController.h"

@interface TabHomeViewController ()<UICollectionViewDataSource,ZLCollectionViewBaseFlowLayoutDelegate>
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (weak, nonatomic) IBOutlet UIView *search_view;

@property (nonatomic, strong) NSArray *section_list;

@property (nonatomic, strong) id p;
@end

@implementation TabHomeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    //blur
    //iVBORw0KGgoAAAANSUhEUgAAAAUAAAADCAIAAADUVFKvAAAAO0lEQVQIHQEwAM//AdKfYvj/B7PI5jEmH/7v1QHDp4IE8+UE8dePuv8E+OABqoZhAwAC1dDEHfsK3AH3klQaGzvofS0AAAAASUVORK5CYII=
    
    //https://p3.douyinpic.com/tos-cn-p-0015/31e754d089054255ad232918b255966f_1588741628~tplv-dy-resize-origshort-autoq-75:248.awebp?from=4257465056_large&s=PackSourceEnum_PUBLISH&se=false&sh=&sc=dynamic_cover&l=2021052114365101013112522619BEB2BD&biz_tag=
    [self.collectionview registerNib:[UINib nibWithNibName:@"HomeWaterfallCell" bundle:nil] forCellWithReuseIdentifier:@"HomeWaterfallCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"HomeNavigateCell" bundle:nil] forCellWithReuseIdentifier:@"HomeNavigateCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"HomeCatalogCell" bundle:nil] forCellWithReuseIdentifier:@"HomeCatalogCell"];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"HomeHeaderView" bundle:nil] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"HomeHeaderView"];
    
    self.search_view.layer.cornerRadius = self.search_view.frame.size.height / 2;
    
    ZLCollectionViewVerticalLayout *layout = [[ZLCollectionViewVerticalLayout alloc]init];
    layout.minimumLineSpacing = 8;
    layout.minimumInteritemSpacing = 8;
    layout.sectionInset = UIEdgeInsetsMake(0, 15, 15, 15);
    layout.layoutType = ColumnLayout;
    layout.delegate = self;
    self.collectionview.collectionViewLayout = layout;
    
//    SGPlayer *player = [SGPlayer player];
//    NSString *path = [NSBundle.mainBundle pathForResource:@"vr.mp4" ofType:nil];
//    [player replaceVideoWithURL:[NSURL fileURLWithPath:path] videoType:SGVideoTypeVR];
//    player.view.frame = UIScreen.mainScreen.bounds;
//    [self.view addSubview:player.view];
//    [player play];
//    self.p = player;
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self fetch_data];
}

-(void)fetch_data{
    [OkHttp GET:@"new_home" parameters:nil success:^(id json) {
        
        self.section_list = json[@"data"];
        [self.collectionview reloadData];
        
    } failure:^(NSError * _Nonnull error) { 
    }];
}

-(NSInteger)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewFlowLayout *)collectionViewLayout columnCountOfSection:(NSInteger)section{
    
    NSArray *section_items = self.section_list[section];
    
    NSDictionary *dic = section_items[0];
    
    int column = [dic[@"column"] intValue];
    if (column <= 0) {
        column = 2;
    }
    return column;
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSArray *section = self.section_list[indexPath.section];
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    
    width = width - 15*2 - 10;
    
    NSDictionary *dic = section[indexPath.row];
    
    float w = [dic[@"width"] floatValue];
    int h = [dic[@"height"] intValue];
    
    return CGSizeMake(w*width, h);
}

-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView{
    
    return self.section_list.count;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
     
    NSArray *section_items = self.section_list[section];
    
    return section_items.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    HomeWaterfallCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"HomeWaterfallCell" forIndexPath:indexPath];
    
    NSArray *section_items = self.section_list[indexPath.section];
    
    NSDictionary *dic = section_items[indexPath.row];
    
    if (dic[@"bg_url"]) {
        
    }else{
        
        cell.title_label.text = dic[@"title"];
        cell.backgroundColor = [Utils hexColor:dic[@"bg_color"]];
        cell.layer.cornerRadius = 8;
        cell.layer.masksToBounds = YES;
    }
    
    if (dic[@"title_color"]) {
        cell.title_label.textColor = [Utils hexColor:dic[@"title_color"]];
    }else{
        float rgb = 34/255.0;
        cell.title_label.textColor = [UIColor colorWithRed:rgb green:rgb blue:rgb alpha:1];
    }
    
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{

    if (indexPath.section == 1) {
        
        ApplyShopController *vc = [[ApplyShopController alloc]init];
        
        [self.navigationController pushViewController:vc animated:YES];
    }else{
        CreateShopController *vc = [[CreateShopController alloc]init];
        [self.navigationController pushViewController:vc animated:YES];
    }
}

- (IBAction)doSearch:(id)sender {
    SearchViewController *vc = [[SearchViewController alloc]init];
    [self.navigationController pushViewController:vc animated:NO];
}

@end
