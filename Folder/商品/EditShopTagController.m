//
//  EditShopTagController.m
//  Folder
//
//  Created by chen on 2021/1/8.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "EditShopTagController.h"
#import "AlignLeftFlowLayout.h"
#import "LabelCollectionCell.h"
#import "Toast.h"


@interface EditShopTagController ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout,UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;
@property (weak, nonatomic) IBOutlet UITextField *input_field;
@property (weak, nonatomic) IBOutlet UILabel *title_label;

@property (nonatomic, strong) NSMutableArray *temp_array;

@end

@implementation EditShopTagController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.temp_array addObjectsFromArray:self.tag_list]; 
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"LabelCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"LabelCollectionCell"];
    
    AlignLeftFlowLayout *layout = [[AlignLeftFlowLayout alloc] init];
    layout.minimumLineSpacing = 12;
    layout.minimumInteritemSpacing = 12;
    layout.sectionInset = UIEdgeInsetsMake(0, 15, 15, 15);
    self.collectionview.collectionViewLayout = layout;
    
    if (self.title_label_text) {
        self.title_label.text = self.title_label_text;
    }
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self.input_field becomeFirstResponder];
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
     
    return self.temp_array.count;
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    NSString *tag = self.temp_array[indexPath.row];
    CGSize size = [tag sizeWithAttributes:@{NSFontAttributeName:[UIFont systemFontOfSize:15]}];
    return CGSizeMake(size.width + 8*2, 40);
}
 
-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    LabelCollectionCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"LabelCollectionCell" forIndexPath:indexPath];
    
    cell.text_label.text = self.temp_array[indexPath.row];
    return cell;
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    [self add_tag:nil];
    return YES;
}

-(IBAction)add_tag:(id)sender{
    NSString *text = self.input_field.text;
    
    text = [text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    self.input_field.text = text;
    
    if (text.length == 0) {
        return;
    }
    
    [self.temp_array addObject:text];
    [self.collectionview reloadData];
    
    self.input_field.text = @"";
}

- (IBAction)apply:(id)sender {
    if (self.temp_array.count == 0) {
        [Toast showWithText:@"请添加店铺标签" inView:self.view];
        return;
    }
    if (self.callbackBlock) {
        self.callbackBlock(self.temp_array);
    }
    [self.navigationController popViewControllerAnimated:YES];
}

-(NSMutableArray *)temp_array{
    if (_temp_array == nil) {
        _temp_array = [NSMutableArray new];
    }
    return _temp_array;
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}
@end
