//
//  SearchViewController.m
//  Folder
//
//  Created by chen on 2020/8/27.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "SearchViewController.h"
#import "SearchResultController.h"
#import "SearchHistoryCell.h"
#import "OkHttp.h"
#import "SearchHistoryClearCell.h"
#import "CollectionFooterLineView.h"

@interface SearchViewController ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout,UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (weak, nonatomic) IBOutlet UITextField *text_field;

@property (nonatomic, strong) NSMutableArray *searchArray;

@property (nonatomic, assign) BOOL showAllHistory;
@property (nonatomic, assign) int default_display_size;

@end

@implementation SearchViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"SearchHistoryCell" bundle:nil] forCellWithReuseIdentifier:@"SearchHistoryCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"SearchHistoryClearCell" bundle:nil] forCellWithReuseIdentifier:@"SearchHistoryClearCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"CollectionFooterLineView" bundle:nil]forSupplementaryViewOfKind:UICollectionElementKindSectionFooter withReuseIdentifier:@"CollectionFooterLineView"];
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self fetch_data];
}

-(void)fetch_data{
    
    [OkHttp GET:@"search/search_histories" parameters:@{} success:^(id  _Nonnull json) {
        
        self.showAllHistory = NO;
        NSDictionary *dic = json[@"data"];
        self.searchArray = dic[@"histories"];
        
        self.default_display_size = [dic[@"default_display_size"] intValue];
        [self.collectionview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    
    [self.text_field becomeFirstResponder];
}

-(CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section{
    
    return 0;
}

-(CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section{
    
    return 0;
}

-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView{
    
    return 2;
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForFooterInSection:(NSInteger)section{
    
    if (section == 0) {
        
        if (self.searchArray.count > self.default_display_size || self.searchArray.count == 0) {
            return CGSizeZero;
        }
    }else if (section == 1 && [self collectionView:collectionView numberOfItemsInSection:section] == 0){
        return CGSizeZero;
    }
    CGFloat width = collectionView.frame.size.width;
    return CGSizeMake(width, 2);
}

-(UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0 && self.searchArray.count > self.default_display_size) {
        return nil;
    }
    CollectionFooterLineView *view = [collectionView dequeueReusableSupplementaryViewOfKind:kind withReuseIdentifier:@"CollectionFooterLineView" forIndexPath:indexPath];
    
    return view;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{

    if (section == 0) {
        if (_showAllHistory) {
            return self.searchArray.count;
        }else{
            if (self.searchArray.count < self.default_display_size) {
                return self.searchArray.count;
            }
            return _default_display_size;
        }
    }else{
        if (self.searchArray.count > _default_display_size) {
            return 1;
        }
        return 0;
    }
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    
    return CGSizeMake(width, 41);
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        
        NSDictionary *dic = self.searchArray[indexPath.row];
        
        SearchHistoryCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"SearchHistoryCell" forIndexPath:indexPath];
        
        cell.text_label.text = dic[@"text"];
        cell.delete_btn.tag = indexPath.row;
        
        [cell.delete_btn addTarget:self action:@selector(delete_item:) forControlEvents:UIControlEventTouchUpInside];
        
        return cell;
    }
    else {
        SearchHistoryClearCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"SearchHistoryClearCell" forIndexPath:indexPath];
        
        if (_showAllHistory) {
            cell.title_label.text = @"清空搜索记录";
        }else{
            cell.title_label.text = @"全部搜索记录";
        }
        return  cell;
    }
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        NSDictionary *dic = self.searchArray[indexPath.row];
        self.text_field.text = dic[@"text"];
        
        [self textFieldShouldReturn:self.text_field];
    }else{
        if (!_showAllHistory) {
            _showAllHistory = YES;
            [collectionView reloadData];
        }else{
            [self clear_histories];
        }
    }
}

-(void)delete_item:(UIButton *)sender{
    NSInteger index = sender.tag;
    
    NSDictionary *dic = self.searchArray[index];
    [OkHttp GET:@"search/delete_history" parameters:@{@"id":dic[@"id"]} success:^(id  _Nonnull json) {
        
        [self.searchArray removeObjectAtIndex:index];
        [self.collectionview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(void)clear_histories{
    
    UIAlertController *vc = [UIAlertController alertControllerWithTitle:@"历史记录清除后无法恢复,是否清除全部记录" message:nil preferredStyle:UIAlertControllerStyleAlert];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [vc addAction:[UIAlertAction actionWithTitle:@"清除" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _Nonnull action) {
        
        [OkHttp GET:@"search/clear_histories" parameters:nil success:^(id  _Nonnull json) {
            
            self.searchArray = nil;
            [self.collectionview reloadData];
            
        } failure:^(NSError * _Nonnull error) {
            
        }];
    }]];
    [self presentViewController:vc animated:YES completion:nil];
}

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [self.view endEditing:YES];
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    
    [textField resignFirstResponder];
    
    SearchResultController *vc = [[SearchResultController alloc]init];
    vc.field = textField;
    [self.navigationController pushViewController:vc animated:NO];
    return YES;
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:NO];
}

@end
