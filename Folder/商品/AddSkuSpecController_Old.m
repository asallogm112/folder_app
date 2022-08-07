//
//  AddSkuSpecController_Old.m
//  Folder
//
//  Created by chen on 2021/1/14.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "AddSkuSpecController_Old.h"
#import "AddSkuItemHeaderCell.h"
#import "LabelCollectionCell.h"
#import "AlignLeftFlowLayout.h"
#import "AddSkuSpecFieldCell.h"
#import "Toast.h"
#import "AddSkuPriceController.h"

@interface AddSkuSpecController_Old ()<UICollectionViewDataSource,UICollectionViewDelegateFlowLayout,UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UITextField *input_field;
@property (weak, nonatomic) IBOutlet UICollectionView *collectionview;

@end

@implementation AddSkuSpecController_Old

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.collectionview registerNib:[UINib nibWithNibName:@"AddSkuItemHeaderCell" bundle:nil] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"AddSkuItemHeaderCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"LabelCollectionCell" bundle:nil] forCellWithReuseIdentifier:@"LabelCollectionCell"];
    [self.collectionview registerNib:[UINib nibWithNibName:@"AddSkuSpecFieldCell" bundle:nil] forCellWithReuseIdentifier:@"AddSkuSpecFieldCell"];
     
    AlignLeftFlowLayout *layout = [[AlignLeftFlowLayout alloc] init];
    layout.minimumLineSpacing = 12;
    layout.minimumInteritemSpacing = 12;
    
    layout.sectionInset = UIEdgeInsetsMake(10, 15, 15, 15);
    self.collectionview.collectionViewLayout = layout;
    
}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    [self.input_field becomeFirstResponder];
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section{
    if (section == 0) {
        return CGSizeZero;
    }
    return CGSizeMake(375, 54); //54 = 38 + 8*2
}

-(UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        return nil;
    }
    
    AddSkuItemHeaderCell *header = [collectionView dequeueReusableSupplementaryViewOfKind:kind withReuseIdentifier:@"AddSkuItemHeaderCell" forIndexPath:indexPath];
    
    header.title_label.text = self.sku_section_array[indexPath.section - 1];
    header.input_field.tag = indexPath.section - 1;
    header.input_field.delegate = self;
    
    return header;
}


-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView{
    return self.sku_section_array.count + 1;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    if (section == 0) {
        return 1;
    }
    NSDictionary *dic = self.sku_section_array[section - 1];
    NSArray *array = dic[@"sku_item_list"];
    return array.count;
}

-(CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        return CGSizeMake(CGRectGetWidth(collectionView.frame) - 30, 15 + 20 + 15 + 40 + 10);
    }
    
    NSDictionary *dic = self.sku_section_array[indexPath.section -1];
    NSArray *array = dic[@"sku_item_list"];
    
    NSString *sku = array[indexPath.row];
    
    CGSize size = [sku sizeWithAttributes:@{NSFontAttributeName:[UIFont systemFontOfSize:14]}];
    
    return CGSizeMake(size.width + 10 * 2, size.height + 8 * 2);
}

-(__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        AddSkuSpecFieldCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"AddSkuSpecFieldCell" forIndexPath:indexPath];
         
        self.input_field = cell.input_field;
        cell.input_field.delegate = self;
        [cell.add_btn addTarget:self action:@selector(add_sku:) forControlEvents:(UIControlEventTouchUpInside)];
        [cell.clear_btn addTarget:self action:@selector(clear_all:) forControlEvents:(UIControlEventTouchUpInside)];
        
        if (self.sku_section_array.count >= 2) {
            cell.input_field.enabled = NO;
            cell.input_field.placeholder = @"最多只能添加 2 个规格";
            [cell.add_btn setTitleColor:[UIColor lightGrayColor] forState:(UIControlStateNormal)];
        }else{
            cell.input_field.enabled = YES;
            cell.input_field.placeholder = @"";
            [cell.add_btn setTitleColor:[UIColor redColor] forState:(UIControlStateNormal)];
        }
        return cell;
    }
    
    NSDictionary *dic = self.sku_section_array[indexPath.section -1];
    NSArray *array = dic[@"sku_item_list"];
    
    NSString *sku = array[indexPath.row];
    
    LabelCollectionCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"LabelCollectionCell" forIndexPath:indexPath];
    
    cell.text_label.text = sku;
    return cell;
}


-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    if (textField == self.input_field) {
        
        [self add_sku:nil];
    }else{
        
        NSString *text = textField.text;
        text = [text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        textField.text = text;
        
        if (text.length == 0) {
            return YES;
        }
        
        NSMutableDictionary *dic = self.sku_section_array[textField.tag];
        NSMutableArray *array = dic[@"sku_item_list"];
        if (array == nil) {
            array = [NSMutableArray new];
            [dic setValue:array forKey:@"sku_item_list"];
        }
        
        [array addObject:text];
        NSIndexPath *index = [NSIndexPath indexPathForRow:array.count - 1 inSection:textField.tag + 1];
        
        [self.collectionview insertItemsAtIndexPaths:@[index]];
        
        textField.text = @"";
    }
    return YES;
}

- (void)add_sku:(id)sender {
    NSString *text = self.input_field.text;
    
    text = [text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    self.input_field.text = text;
    
    if (text.length == 0) {
        return;
    }
    
    if (self.sku_section_array.count >= 2) {
        self.input_field.text = @"";
        [Toast showWithText:@"最多添加 2 个规格" inView:self.view];
        [self.view endEditing:YES];
        return;
    }
    
    [self.sku_section_array addObject:text];
    
    NSIndexSet *set = [NSIndexSet indexSetWithIndex:self.sku_section_array.count];
    [self.collectionview insertSections:set];
    
    if (self.sku_section_array.count >= 2) {
        [self.collectionview reloadSections:[NSIndexSet indexSetWithIndex:0]];
    }
    
    self.input_field.text = @"";
}

- (void)clear_all:(id)sender {
    [self.sku_section_array removeAllObjects];
    [self.collectionview reloadData];
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self.view endEditing:YES];
}

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [self.view endEditing:YES];
}

-(NSMutableArray *)sku_section_array{
    if (_sku_section_array == nil) {
        _sku_section_array = [NSMutableArray new];
    }
    return _sku_section_array;
}

- (IBAction)doApply:(id)sender {
    
    if (self.sku_section_array.count == 0) {
        return;
    }
    
    for (NSDictionary *dic in self.sku_section_array) {
        NSArray *array = dic[@"sku_item_list"];
        if (array.count == 0) {
            [Toast showWithText:[NSString stringWithFormat:@"请添加 %@ 规格",dic[@"title"]] inView:self.view];
            return;
        }
    }
    
    AddSkuPriceController *vc = [[AddSkuPriceController alloc]init];
    vc.sku_section_array = self.sku_section_array;
    
    [self.navigationController pushViewController:vc animated:YES];
}
 
- (IBAction)popVC:(id)sender {
    if (self.completion) {
        self.completion(self.sku_section_array, @{}.mutableCopy);
    }
    [self.navigationController popViewControllerAnimated:YES];
}

@end
