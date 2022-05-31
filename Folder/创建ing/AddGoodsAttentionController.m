//
//  AddGoodsAttentionController.m
//  Folder
//
//  Created by chen on 2022/5/5.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "AddGoodsAttentionController.h"
#import "AddSkuSectionHeader.h"
#import "AddSkuItemCell_Footer.h"
#import "AddSkuItemCell.h"
#import "InputFieldPopView.h"

@interface AddGoodsAttentionController ()<UITextFieldDelegate,UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, assign) BOOL sku_modified;

@property (nonatomic, strong) NSMutableArray *attention_section_array;
@end

@implementation AddGoodsAttentionController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"AddSkuItemCell" bundle:nil] forCellReuseIdentifier:@"AddSkuItemCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"AddSkuItemCell_Image" bundle:nil] forCellReuseIdentifier:@"AddSkuItemCell_Image"];
    [self.tableview registerNib:[UINib nibWithNibName:@"AddSkuItemCell_Footer" bundle:nil] forCellReuseIdentifier:@"AddSkuItemCell_Footer"];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"AddSkuSectionHeader" bundle:nil] forHeaderFooterViewReuseIdentifier:@"AddSkuSectionHeader"];
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    
    return self.attention_section_array.count + 1;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    if (section == self.attention_section_array.count) {
        return 1;
    }
    NSDictionary *sku_dic = self.attention_section_array[section];
    NSArray *sku_array = sku_dic[@"attention_item_list"];
    return sku_array.count + 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    
    if (section == self.attention_section_array.count) {
        return 0.1;
    }
    return 50;
}


-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{
    
    if (section == self.attention_section_array.count) {
        return nil;
    }
    AddSkuSectionHeader *view = [tableView dequeueReusableHeaderFooterViewWithIdentifier:@"AddSkuSectionHeader"];
    
    view.contentView.backgroundColor = [UIColor whiteColor];;
    
    view.delete_btn.tag = section;
    [view.delete_btn addTarget:self action:@selector(delete_section:) forControlEvents:(UIControlEventTouchUpInside)];
    
    NSDictionary *sku_dic = self.attention_section_array[section];
    view.title_label.text = sku_dic[@"title"];
    return view;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == self.attention_section_array.count) { //最底下
        
        AddSkuItemCell_Footer *cell = [tableView dequeueReusableCellWithIdentifier:@"AddSkuItemCell_Footer"];
        
        return cell;
    }
    
    NSDictionary *sku_dic = self.attention_section_array[indexPath.section];
    NSArray *sku_array = sku_dic[@"attention_item_list"];
    
    AddSkuItemCell *cell = [tableView dequeueReusableCellWithIdentifier:@"AddSkuItemCell" forIndexPath:indexPath];
    
    cell.input_field.tag = indexPath.section;
    cell.input_field.delegate = self;

    if (indexPath.row == sku_array.count) {
        cell.delete_btn.hidden = YES;
        cell.input_field.text = @"";
    }else{
        cell.delete_btn.hidden = NO;
        NSMutableDictionary *dic = sku_array[indexPath.row];
        cell.input_field.text = dic[@"title"];
        cell.input_field.delegate = cell;
        cell.dic = dic;

        cell.delete_btn.tag = indexPath.section * 1000 + indexPath.row;
        
        [cell.delete_btn addTarget:self action:@selector(delete_sku_item:) forControlEvents:(UIControlEventTouchUpInside)];
    }
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.row == [self tableView:tableView numberOfRowsInSection:0] - 1) {
        [self add_sku_section];
    }
}

-(void)delete_section:(UIButton *)sender{
    [self.attention_section_array removeObjectAtIndex:sender.tag];
    [self.tableview reloadData];
    
    self.sku_modified = YES;
}

-(void)delete_sku_item:(UIButton *)sender{
    NSInteger tag = sender.tag;
    
    NSInteger section = floorf(tag / 1000);
    NSInteger row = tag % 1000;
    
    NSDictionary *sku_dic = self.attention_section_array[section];
    NSMutableArray *sku_array = sku_dic[@"attention_item_list"];
    [sku_array removeObjectAtIndex:row];
    [self.tableview reloadData];
    
    self.sku_modified = YES;
}

-(void)add_sku_section{
    
    InputFieldPopView *view = [[UINib nibWithNibName:@"InputFieldPopView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    
    view.completion = ^(NSString * _Nonnull text) {
        
        NSMutableDictionary *sku_dic = @{}.mutableCopy;
        [sku_dic setValue:text forKey:@"title"];
        [sku_dic setValue:self.goods_id forKey:@"goods_id"];
        [sku_dic setValue:@"1" forKey:@"is_sku_section"];
        [sku_dic setValue:@(self.attention_section_array.count) forKey:@"sort_weight"];
        
        [self.attention_section_array addObject:sku_dic];
        [self.tableview reloadData];
        
        self.sku_modified = YES;
    };
    [view showAnimated];
    
}

-(void)textFieldDidEndEditing:(UITextField *)textField{
    NSInteger section = textField.tag;
    NSString *text = textField.text;
    
    if (text.length == 0) {
        return;
    }
    
    NSMutableDictionary *sku_dic = self.attention_section_array[section];
    NSMutableArray *attention_item_list = sku_dic[@"attention_item_list"];
    
    if (attention_item_list == nil) {
        attention_item_list = [NSMutableArray new];
        [sku_dic setValue:attention_item_list forKey:@"attention_item_list"];
    }
    NSMutableDictionary *item_dic = @{}.mutableCopy;
    
    [item_dic setValue:self.goods_id forKey:@"goods_id"];
    [item_dic setValue:text forKey:@"title"];
    [item_dic setValue:@"0" forKey:@"is_sku_section"];
    [item_dic setValue:sku_dic[@"title"] forKey:@"belong_to"];
    [item_dic setValue:@(attention_item_list.count) forKey:@"sort_weight"];
    
    [attention_item_list addObject:item_dic];
    [self.tableview reloadData];
    
    self.sku_modified = YES;
}

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [self.view endEditing:YES];
}

-(NSMutableArray *)attention_section_array{
    if (_attention_section_array == nil) {
        _attention_section_array = [NSMutableArray new];
    }
    return _attention_section_array;
}

-(void)post_data{
    
}

- (IBAction)popVC:(id)sender {
    
    if (self.sku_modified) {
        
        UIAlertController *vc = [UIAlertController alertControllerWithTitle:@"退出后不会保存本次编辑内容, 您可以选择保存草稿, 以便后续编辑" message:@"" preferredStyle:(UIAlertControllerStyleAlert)];
        
        [vc addAction:[UIAlertAction actionWithTitle:@"直接退出" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
            
            [self.navigationController popViewControllerAnimated:YES];

        }]];
        
        [vc addAction:[UIAlertAction actionWithTitle:@"保存草稿" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
                
            [self post_data];
            [self.navigationController popViewControllerAnimated:YES];

        }]];
        [vc addAction:[UIAlertAction actionWithTitle:@"关闭" style:(UIAlertActionStyleCancel) handler:nil]];

        [self presentViewController:vc animated:YES completion:nil];
        
    }else{
        [self.navigationController popViewControllerAnimated:YES];
    }
}
@end
