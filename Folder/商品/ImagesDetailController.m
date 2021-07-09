//
//  ImagesDetailController.m
//  Folder
//
//  Created by chen on 2021/2/23.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "ImagesDetailController.h"
#import "HttpClient.h"
#import "ImageCollectionCell.h"
#import "AlignLeftFlowLayout.h"
#import "ImagePreview.h"
#import "GoodsInfoPopView.h"

@interface ImagesDetailController ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>{
    CGPoint _draggingPoint;
    BOOL _isDragging;
}

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (weak, nonatomic) IBOutlet UIVisualEffectView *blur_view;

@property (nonatomic, strong) NSDictionary *goods_dic;

@property (nonatomic, strong) GoodsInfoPopView *goods_info_pop_view;

@property (nonatomic, assign) CGFloat safeAreaTop;
@end

@implementation ImagesDetailController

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
    
    [self fetch_data];
}

-(void)viewSafeAreaInsetsDidChange{
    [super viewSafeAreaInsetsDidChange];
    
    UIEdgeInsets safeAreaInsets = self.view.safeAreaInsets;
    self.safeAreaTop = safeAreaInsets.top;
    
    CGFloat y = safeAreaInsets.top + 44; //+44 navi height
    
    CGSize screen_size = UIScreen.mainScreen.bounds.size;
    self.goods_info_pop_view.frame = CGRectMake(0, y, screen_size.width, screen_size.height - y); //y在导航条下面
    
    [self.goods_info_pop_view safeAreaInsetsDidChange:safeAreaInsets]; //告诉它, safeArea 是多少.
    [self.view addSubview:self.goods_info_pop_view];
    
    [self.goods_info_pop_view addObserver:self forKeyPath:@"frame" options:(NSKeyValueObservingOptionNew) context:nil];
}

-(void)fetch_data{
    
    NSMutableDictionary *params = @{}.mutableCopy;
    [params setValue:self.goods_id forKey:@"goods_id"];
    
    [HttpClient GET:@"goods/goods_detail" parameters:params success:^(id  _Nonnull json) {
        
        self.goods_dic = json[@"data"];
        self.goods_info_pop_view.goods_dic = self.goods_dic;
         
        [self.collectionview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    NSArray *banner_list = self.goods_dic[@"banner_list"];
    
    return banner_list.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSArray *banner_list = self.goods_dic[@"banner_list"];
    NSDictionary *dic = banner_list[indexPath.row];
    
    ImageCollectionCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"ImageCollectionCell" forIndexPath:indexPath];
    
    cell.image_view.backgroundColor = [UIColor colorWithRed:44/255.0 green:44/255.0 blue:44/255.0 alpha:1]; //2c 2c 2c
    
    [cell.image_view sd_setImageWithURL:[NSURL URLWithString:dic[@"image_url_small"]]];
    
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSArray *banner_list = self.goods_dic[@"banner_list"];
    UICollectionViewCell *cell = [collectionView cellForItemAtIndexPath:indexPath];
    
    CGRect cellFrame = [self.view convertRect:cell.frame fromView:cell];
    
    ImagePreview *preview_view = [ImagePreview showImageDicArray:banner_list originalAnimationFrame:cellFrame  index:indexPath.row];
    preview_view.superCollectionview = self.collectionview;
    
}

-(void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context{
    if ([@"frame" isEqualToString:keyPath]) {
        CGRect frame = [change[NSKeyValueChangeNewKey] CGRectValue];
        
        CGFloat y = frame.origin.y;
        CGFloat navi_height = self.safeAreaTop + 44;
        
        if (y <= 100 + navi_height) { //临界点
            
            CGFloat ratio = (y - navi_height) / 100;
            ratio = 1 - ratio;
            self.blur_view.hidden = NO;
            self.blur_view.alpha = ratio;
        }else{
            self.blur_view.hidden = YES;
        }
    }
}

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    _isDragging = YES;
    _draggingPoint = scrollView.contentOffset;
}

-(void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate{
    _isDragging = NO;
}

-(void)scrollViewDidScroll:(UIScrollView *)scrollView{
    
    if (_isDragging == NO) {
        return;
    }
    
    CGPoint offset = scrollView.contentOffset;
    
    if (offset.y - _draggingPoint.y > 0) {
        [self.goods_info_pop_view scrollToInVisible];
    }else{
        [self.goods_info_pop_view scrollToVisible];
    }
}

-(GoodsInfoPopView *)goods_info_pop_view{
    if (_goods_info_pop_view == nil) {
        _goods_info_pop_view = [[UINib nibWithNibName:@"GoodsInfoPopView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    }
    return _goods_info_pop_view;
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}

@end
