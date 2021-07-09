//
//  SkuListPopView.m
//  Folder
//
//  Created by chen on 2021/1/25.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "SkuListPopView.h"
#import "AlignLeftFlowLayout.h"
#import "LabelCollectionCell.h"
#import "LabelCollectionHeader.h"
#import <SDWebImage.h>
#import "BuyQuantityCell.h"
#import "Toast.h"
#import "HttpClient.h"
#import "ImagePreview.h"

@interface SkuListPopView ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

@property (weak, nonatomic) IBOutlet UIView *main_view;
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;

@property (weak, nonatomic) IBOutlet UIImageView *cover_image;
@property (weak, nonatomic) IBOutlet UILabel *price_label;
@property (weak, nonatomic) IBOutlet UILabel *spec_label;
@property (nonatomic, strong) UITextField *quantity_field;

@property (nonatomic, strong) NSMutableDictionary *selectedSpecDic;
@property (nonatomic, strong) Toast *toast_view;
@end

@implementation SkuListPopView

-(void)awakeFromNib{
    [super awakeFromNib];
    
    self.frame = UIScreen.mainScreen.bounds;
    
    AlignLeftFlowLayout *layout = [[AlignLeftFlowLayout alloc] init];
    layout.minimumLineSpacing = 8;
    layout.minimumInteritemSpacing = 8;
    layout.sectionInset = UIEdgeInsetsMake(0, 15, 0, 15);
    self.collectionview.collectionViewLayout = layout;
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"LabelCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"LabelCollectionCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"BuyQuantityCell" bundle:nil] forCellWithReuseIdentifier:@"BuyQuantityCell"];

    [self.collectionview registerNib:[UINib nibWithNibName:@"LabelCollectionHeader" bundle:nil] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"LabelCollectionHeader"];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShowNotification:) name:UIKeyboardWillShowNotification object:nil];
}

-(void)fetch_data{
    NSMutableDictionary *params = @{}.mutableCopy;
    [params setValue:_goods_dic[@"goods_id"] forKey:@"goods_id"];
    
    [HttpClient GET:@"goods/sku_list" parameters:params success:^(id  _Nonnull json) {
        
        self.goods_dic = json[@"data"];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(void)setSelected_sku_combine:(NSString *)selected_sku_combine{
    NSArray *sku_array = [selected_sku_combine componentsSeparatedByString:@","];
    
    for (NSString *title in sku_array) {
        NSString *key = [NSString stringWithFormat:@"%@",@([sku_array indexOfObject:title])];
        [self.selectedSpecDic setValue:title forKey:key];
    }
    [self.collectionview reloadData];
}

-(void)setGoods_dic:(NSDictionary *)goods_dic{
    if (_goods_dic == goods_dic) {
        return;
    }
    _goods_dic = goods_dic;
    
    if (_goods_dic[@"sku_spec_list"] == nil) {
        [self fetch_data];
    }
    
    [self.cover_image sd_setImageWithURL:[NSURL URLWithString:_goods_dic[@"cover_url"]]];
    self.price_label.text = [NSString stringWithFormat:@"¥%@",_goods_dic[@"price"]];
    
    [self.collectionview reloadData];
}

-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView{
    
    NSArray *sku_spec_list = self.goods_dic[@"sku_spec_list"];
    
    if (sku_spec_list.count == 0) {
        return 0;
    }
    return sku_spec_list.count + 1;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    
    NSArray *sku_spec_list = self.goods_dic[@"sku_spec_list"];
    
    if (section == sku_spec_list.count) { //最后一个 buy_quantity cell
        return 1;
    }
    
    NSDictionary *spec_dic = sku_spec_list[section];
    NSArray *sku_spec_item_list = spec_dic[@"sku_spec_item_list"];
    
    return sku_spec_item_list.count;
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSArray *sku_spec_list = self.goods_dic[@"sku_spec_list"];
    
    UICollectionViewFlowLayout *layout = (UICollectionViewFlowLayout *)collectionViewLayout;
    
    if (indexPath.section >= sku_spec_list.count) { //buy quantity
        return CGSizeMake(CGRectGetWidth(collectionView.frame) - layout.sectionInset.left - layout.sectionInset.right, 60);
    }
    
    NSDictionary *spec_dic = sku_spec_list[indexPath.section];
    
    NSArray *sku_spec_item_list = spec_dic[@"sku_spec_item_list"];
    NSDictionary *item_dic = sku_spec_item_list[indexPath.row];
    
    CGSize size = [item_dic[@"title"] sizeWithAttributes:@{NSFontAttributeName:[UIFont systemFontOfSize:14]}];
    
    return CGSizeMake(size.width + 10 * 2, size.height + 8 * 2);
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section{
    
    NSArray *sku_spec_list = self.goods_dic[@"sku_spec_list"];
    if (section == sku_spec_list.count) { //buy quantity
        return CGSizeZero;
    }
    return CGSizeMake(CGRectGetWidth(collectionView.frame), 54); //buy quantity
}

-(UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath{
    
    NSArray *sku_spec_list = self.goods_dic[@"sku_spec_list"];
    
    if ([kind isEqualToString:UICollectionElementKindSectionHeader] && indexPath.section < sku_spec_list.count) {
        
        LabelCollectionHeader *header = [collectionView dequeueReusableSupplementaryViewOfKind:kind withReuseIdentifier:@"LabelCollectionHeader" forIndexPath:indexPath];
        
        NSDictionary *spec_dic = sku_spec_list[indexPath.section];
        
        header.title_label.text = spec_dic[@"title"];
        return header;
    }
    return nil;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSArray *sku_spec_list = self.goods_dic[@"sku_spec_list"];
    
    if (indexPath.section == sku_spec_list.count) { //购买数量 cell
        
        BuyQuantityCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"BuyQuantityCell" forIndexPath:indexPath];
         
        self.quantity_field = cell.quantity_field;
        return cell;
    }
    
    NSDictionary *spec_dic = sku_spec_list[indexPath.section];
    
    NSArray *array = spec_dic[@"sku_spec_item_list"];
    NSDictionary *item_dic = array[indexPath.row];
    
    LabelCollectionCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"LabelCollectionCell" forIndexPath:indexPath];
     
    cell.text_label.text = item_dic[@"title"];
    
    NSString *key = [NSString stringWithFormat:@"%@",@(indexPath.section)];
    NSString *sku = self.selectedSpecDic[key];
    
    if ([item_dic[@"title"] isEqualToString:sku]) {
        
        cell.text_label.textColor = [UIColor redColor];
        cell.bg_view.backgroundColor = [[UIColor redColor] colorWithAlphaComponent:0.10];
    }else{
        cell.text_label.textColor = [UIColor darkGrayColor];
        cell.bg_view.backgroundColor = [UIColor groupTableViewBackgroundColor];
    }
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSArray *sku_spec_list = self.goods_dic[@"sku_spec_list"];

    if (indexPath.section >= sku_spec_list.count) {
        return;
    }
    
    NSDictionary *spec_dic = sku_spec_list[indexPath.section];
    NSArray *sku_spec_item_list = spec_dic[@"sku_spec_item_list"];
    
    NSDictionary *spec_item_dic = sku_spec_item_list[indexPath.row];
    
    NSString *key = [NSString stringWithFormat:@"%@",@(indexPath.section)];
    NSString *exsit = _selectedSpecDic[key];
    
    if ([exsit isEqualToString:spec_item_dic[@"title"]]) {
        [self.selectedSpecDic removeObjectForKey:key];
    }else{
        [self.selectedSpecDic setValue:spec_item_dic[@"title"] forKey:key];
    }
    
    //按序 过滤
    NSMutableArray *sku_array = @[].mutableCopy;
    for (int i = 0; i < _selectedSpecDic.allValues.count; i++) {
        NSString *key = [NSString stringWithFormat:@"%@",@(i)];
        
        NSString *sku_title = _selectedSpecDic[key];
        if (sku_title == nil) {
            continue;
        }
        [sku_array addObject:sku_title];
    }
    //sku_combine
    NSString *sku_combine = [sku_array componentsJoinedByString:@","];
    
    self.spec_label.text = [NSString stringWithFormat:@"已选规格: %@",sku_combine];
    
    NSArray *sku_price_list = self.goods_dic[@"sku_price_list"];
    for (NSDictionary *sku_price_dic in sku_price_list) {
        
        if ([sku_combine isEqualToString:sku_price_dic[@"sku_combine"]]) {
            
            self.price_label.text = [NSString stringWithFormat:@"¥%@",sku_price_dic[@"price"]];
            self.spec_label.text = [NSString stringWithFormat:@"已选规格: %@",sku_combine];
            break;
        }
    }
    [self.collectionview reloadData];
}

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [self endEditing:YES];
}

-(void)keyboardWillShowNotification:(NSNotification *)noti{
    
    NSDictionary *userInfo = noti.userInfo;
    CGRect frame = [userInfo[UIKeyboardFrameEndUserInfoKey] CGRectValue];
    
    [self.collectionview setContentOffset:CGPointMake(0, frame.size.height)];
}

-(void)showAnimated{
    
    UINavigationController *navi = (id)UIApplication.sharedApplication.keyWindow.rootViewController;
    UIViewController *topVC = navi.visibleViewController; //UITabBarController
    [topVC.view addSubview:self];
    
    CGFloat height = self.main_view.frame.size.height;
    self.main_view.transform = CGAffineTransformMakeTranslation(0, height);
     
    [UIView animateWithDuration:0.2 delay:0 options:UIViewAnimationOptionCurveEaseOut animations:^{
        
        self.main_view.transform = CGAffineTransformIdentity;
        self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.5];
    } completion:nil];
}

- (IBAction)hideAnimated:(id)sender {
    
    CGFloat height = self.main_view.frame.size.height;
     
    [UIView animateWithDuration:0.2 delay:0 options:UIViewAnimationOptionCurveEaseOut animations:^{
        self.main_view.transform = CGAffineTransformMakeTranslation(0, height);
        self.backgroundColor = [UIColor clearColor];
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

- (IBAction)apply:(id)sender {
    
    NSArray *sku_spec_list = self.goods_dic[@"sku_spec_list"];
    
    for (int i = 0; i < sku_spec_list.count; i ++) {
        
        NSString *key = [NSString stringWithFormat:@"%d",i];
        NSString *title = self.selectedSpecDic[key];
        
        if (title.length == 0) {
            NSDictionary *dic = sku_spec_list[i];
            NSString *text = [NSString stringWithFormat:@"请选择 %@",dic[@"title"]];
            [self.toast_view removeFromSuperview];
            self.toast_view = [Toast showWithText:text inView:self];
            return;
        }
    }
    
    //按序 过滤
    NSMutableArray *sku_array = @[].mutableCopy;
    for (int i = 0; i < _selectedSpecDic.allValues.count; i++) {
        NSString *key = [NSString stringWithFormat:@"%@",@(i)];
        
        NSString *sku_title = _selectedSpecDic[key];
        [sku_array addObject:sku_title];
    }
    //sku_combine
    NSString *sku_combine = [sku_array componentsJoinedByString:@","];
    
    NSArray *sku_price_list = self.goods_dic[@"sku_price_list"];
    
    NSString *sku_price_id;
    NSString *sku_price;
    
    for (NSDictionary *dic in sku_price_list) {
        if ([dic[@"sku_combine"] isEqualToString:sku_combine]) {
            sku_price_id = dic[@"sku_price_id"];
            sku_price = dic[@"price"];
            break;
        }
    }
    
    NSMutableDictionary *params = @{}.mutableCopy;
    
    [params setValue:sku_price forKey:@"add_price"];
    [params setValue:sku_combine forKey:@"sku_combine"];
    [params setValue:sku_price_id forKey:@"sku_price_id"];
    [params setValue:self.quantity_field.text forKey:@"count"];
    [params setValue:self.goods_dic[@"goods_id"] forKey:@"goods_id"];
    [params setValue:self.goods_dic[@"shop_id"] forKey:@"shop_id"];
    
    if (self.confirmBlock) {
        self.confirmBlock(params);
    }
    [self hideAnimated:nil];
}

- (IBAction)previewCoverImage:(UIButton *)sender {
    
    CGRect originalAnimationFrame = [self convertRect:sender.frame fromView:self.main_view];
    
    NSString *cover_url = self.goods_dic[@"cover_url"];
    
    NSMutableDictionary *image = @{}.mutableCopy;
    [image setValue:cover_url forKey:@"image_url_large"];
    
    [ImagePreview showImageDicArray:@[image] originalAnimationFrame:originalAnimationFrame  index:0];
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self endEditing:YES];
}

-(NSMutableDictionary *)selectedSpecDic{
    if (_selectedSpecDic == nil) {
        _selectedSpecDic = [NSMutableDictionary new];
    }
    return _selectedSpecDic;
}

@end
