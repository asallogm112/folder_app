//
//  EditStickerController.m
//  Folder
//
//  Created by chen on 2020/5/15.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "EditStickerController.h"
#import "EditStickerCell.h"
#import "LabelCollectionCell.h"
#import "HttpClient.h"

@interface EditStickerController ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (nonatomic, strong) NSArray *data_array;
@property (nonatomic, strong) UITextField *input_field;
@end

@implementation EditStickerController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"EditStickerCell" bundle:nil] forCellWithReuseIdentifier:@"EditStickerCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"LabelCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"LabelCollectionCell"];
    
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc]init];
    layout.minimumLineSpacing = 10;
    layout.minimumInteritemSpacing = 10;
    layout.sectionInset = UIEdgeInsetsMake(0, 15, 0, 15);
    self.collectionview.collectionViewLayout = layout;
    
    //置顶 - 推荐 - 招牌 - 特色 - 主推  - 打折 - 优惠 - 精选 - 特价 - 团购 - 超值 ...
    [self fetch_data];
}

-(void)fetch_data{
    [HttpClient GET:@"shop/sticker_array" parameters:nil success:^(id  _Nullable json) {
        NSArray *array = json[@"data"];
        self.data_array = array;
        if (array == nil || array.count == 0) {
            self.data_array = @[@"置顶",@"推荐",@"招牌",@"特色",@"精选",@"特价",@"超值",@"爆款"];
        }
        [self.collectionview reloadData];
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width;
    if (indexPath.section == 0) {
        return CGSizeMake(width, 15 + 20 + 15 + 40 + 20 + 20 + 15);
    }
    return CGSizeMake((width - 30 - 10 * 4) /5, 40);
}

-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView{
    return 2;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    if (section == 0) {
        return 1;
    }
    return self.data_array.count;
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
   
    if (indexPath.section == 0) {
        EditStickerCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"EditStickerCell" forIndexPath:indexPath];
        
        self.input_field = cell.input_field;
        return cell;
    }else{
        LabelCollectionCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"LabelCollectionCell" forIndexPath:indexPath];
        
        NSString *title = self.data_array[indexPath.row];
        cell.text_label.text = title;
        return cell;
    }
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.section == 1) {
        NSString *title = self.data_array[indexPath.row];
        self.input_field.text = title;
    }
}

- (IBAction)apply:(id)sender {
    if (self.callbackBlock) {
        NSString *title = self.input_field.text;
        self.callbackBlock(title);
    }
    [self popVC:nil];
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self.view endEditing:YES];
}

@end
