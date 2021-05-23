//
//  AllGoodsPopView.m
//  Folder
//
//  Created by chen on 2021/1/18.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "AllGoodsPopView.h"
#import "CategoryGoodsCell.h"
#import "AlignLeftFlowLayout.h"
#import "HttpClient.h"
#import <MJExtension.h>

@interface AllGoodsPopView ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

@property (weak, nonatomic) IBOutlet UIView *main_view;
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (nonatomic, strong) NSArray *dataSource;

@property (nonatomic, strong) NSMutableArray *selected_array;
 

@end

@implementation AllGoodsPopView

-(void)awakeFromNib{
    [super awakeFromNib];
    self.frame = UIScreen.mainScreen.bounds;
    [self.collectionview registerNib:[UINib nibWithNibName:@"CategoryGoodsCell" bundle:nil] forCellWithReuseIdentifier:@"CategoryGoodsCell"];
    
    AlignLeftFlowLayout *layout = [[AlignLeftFlowLayout alloc]init];
    layout.minimumLineSpacing = 6;
    layout.minimumInteritemSpacing = 6;
    layout.sectionInset = UIEdgeInsetsMake(6, 6, 6, 6); //t l b r
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    CGFloat item_width = (width - layout.minimumInteritemSpacing * 2 - layout.sectionInset.left - layout.sectionInset.right) / 3;
    
    layout.itemSize = CGSizeMake(item_width, item_width * 3/4 + 8 + 36 + 8 + 21 + 8);
    self.collectionview.collectionViewLayout = layout;
}

-(void)setGoods_list:(NSArray *)goods_list{
    _goods_list = goods_list;
    _dataSource = goods_list;
    [self.collectionview reloadData];
    
    [self filter_goods:nil];
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return self.dataSource.count;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    CategoryGoodsCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"CategoryGoodsCell" forIndexPath:indexPath];
    
    NSDictionary *dic = self.dataSource[indexPath.row];
    [cell fill_view:dic];
    
    if ([self.selected_array containsObject:dic]) {
        [cell.check_btn setImage:[UIImage imageNamed:@"check_circle_s"] forState:(UIControlStateNormal)];
    }else{
        [cell.check_btn setImage:[UIImage imageNamed:@"check_circle_n"] forState:(UIControlStateNormal)];
    } 
    cell.check_btn.hidden = NO;
    return cell;
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = self.dataSource[indexPath.row];
    
    if ([self.selected_array containsObject:dic]) {
        [self.selected_array removeObject:dic];
    }else{
        [self.selected_array addObject:dic];
    }
    [self.collectionview reloadData];
}

-(void)showAnimated{
    [UIApplication.sharedApplication.keyWindow addSubview:self];
    CGFloat height = self.main_view.frame.size.height;
    
    self.main_view.transform = CGAffineTransformMakeTranslation(0, height);
    self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0];
    [UIView animateWithDuration:0.2 animations:^{
        self.main_view.transform = CGAffineTransformIdentity;
        self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.50];
    }];
}

-(void)hideAnimated{
    CGFloat height = self.main_view.frame.size.height;
    
    self.main_view.transform = CGAffineTransformIdentity;
    [UIView animateWithDuration:0.2 animations:^{
        self.main_view.transform = CGAffineTransformMakeTranslation(0, height);
        self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0];
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}


- (IBAction)filter_goods:(UIButton *)sender {
    
    sender.selected = !sender.selected;
    
    if (sender.selected) {
        
        [sender setImage:[UIImage imageNamed:@"check_circle_s"] forState:(UIControlStateNormal)];
        self.dataSource = self.goods_list;
        
    }else{
        
        [sender setImage:[UIImage imageNamed:@"check_circle_n"] forState:(UIControlStateNormal)];
        
        NSMutableArray *array = [NSMutableArray new];
        
        for (NSDictionary *dic in self.goods_list) {
            NSString *category_id = dic[@"category_id"];
            
            if (category_id.length == 0) {
                [array addObject:dic];
            }
        }
        self.dataSource = array;
    }
    
    [self.collectionview reloadData];
}

- (IBAction)confirm:(UIButton *)sender {
     
    if (self.selected_array.count > 0) {
        NSMutableString *goods_ids = [NSMutableString string];
        
        for (NSDictionary *dic in self.selected_array) {
            [goods_ids appendFormat:@"%@,",dic[@"goods_id"]];
        }
        
        sender.enabled = NO;
        
        NSMutableDictionary *params = @{}.mutableCopy;
        [params setValue:self.category_id forKey:@"category_id"];
        [params setValue:goods_ids forKey:@"goods_ids"];
        
        [HttpClient GET:@"shop/update_goods_category" parameters:params success:^(id  _Nonnull json) {
            
            sender.enabled = YES;

            if (self.callback) {
                self.callback();
            }
            [self.selected_array removeAllObjects];
            [self hideAnimated];
            
        } failure:^(NSError * _Nonnull error) {
            sender.enabled = YES;
        }];
    }
}

- (IBAction)cancel:(id)sender {
    [self.selected_array removeAllObjects];
    [self hideAnimated];
}

-(NSMutableArray *)selected_array{
    if (_selected_array == nil) {
        _selected_array = [NSMutableArray new];
    }
    return _selected_array;
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self cancel:nil];
}
@end
