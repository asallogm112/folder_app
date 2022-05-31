//
//  AddSkuSpecController.m
//  Folder
//
//  Created by chen on 2022/4/30.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "AddSkuSpecController.h"

#import "AddSkuItemCell.h"
#import "AddSkuItemCell_Image.h"
#import "AddSkuSectionHeader.h"
#import "AddSkuItemCell_Footer.h"
#import "AddSkuPriceController.h"
#import "InputFieldPopView.h"
#import "HttpClient.h"

@interface AddSkuSpecController ()<UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, assign) BOOL sku_modified;

@end

@implementation AddSkuSpecController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"AddSkuItemCell" bundle:nil] forCellReuseIdentifier:@"AddSkuItemCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"AddSkuItemCell_Image" bundle:nil] forCellReuseIdentifier:@"AddSkuItemCell_Image"];
    [self.tableview registerNib:[UINib nibWithNibName:@"AddSkuItemCell_Footer" bundle:nil] forCellReuseIdentifier:@"AddSkuItemCell_Footer"];
    [self.tableview registerNib:[UINib nibWithNibName:@"AddSkuSectionHeader" bundle:nil] forHeaderFooterViewReuseIdentifier:@"AddSkuSectionHeader"];
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    
    if (self.sku_section_array.count < 2) {
        return self.sku_section_array.count + 1;
    }
    return self.sku_section_array.count;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    if (section == self.sku_section_array.count) {
        return 1;
    }
    NSDictionary *sku_dic = self.sku_section_array[section];
    NSArray *sku_array = sku_dic[@"sku_item_list"];
    return sku_array.count + 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    
    if (section == self.sku_section_array.count) {
        return 0.1;
    }
    return 50;
}

-(CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    return 10;
}

-(UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section{
    
    if (section == self.sku_section_array.count) {
        return nil;
    }
    AddSkuSectionHeader *view = [tableView dequeueReusableHeaderFooterViewWithIdentifier:@"AddSkuSectionHeader"];
    
    view.contentView.backgroundColor = [UIColor whiteColor];;
    
    view.delete_btn.tag = section;
    [view.delete_btn addTarget:self action:@selector(delete_section:) forControlEvents:(UIControlEventTouchUpInside)];
    
    NSDictionary *sku_dic = self.sku_section_array[section];
    view.title_label.text = sku_dic[@"title"];
    return view;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == self.sku_section_array.count) { //最底下
        
        AddSkuItemCell_Footer *cell = [tableView dequeueReusableCellWithIdentifier:@"AddSkuItemCell_Footer"];
        
        cell.title_label.text = [NSString stringWithFormat:@"+ 添加(%zd/2)",self.sku_section_array.count];
        
        return cell;
    }
    
    NSDictionary *sku_dic = self.sku_section_array[indexPath.section];
    NSArray *sku_array = sku_dic[@"sku_item_list"];
    
    if (indexPath.section == 0) {
        
        AddSkuItemCell_Image *cell = [tableView dequeueReusableCellWithIdentifier:@"AddSkuItemCell_Image" forIndexPath:indexPath];
        
        cell.input_field.tag = indexPath.section;
        cell.input_field.delegate = self;
                
        if (indexPath.row == sku_array.count) {
            cell.delete_btn.hidden = YES;
            cell.input_field.text = @"";
        }else{
            cell.image_btn.hidden = NO;
            cell.delete_btn.hidden = NO;
            NSMutableDictionary *dic = sku_array[indexPath.row];
            cell.input_field.text = dic[@"title"];
            cell.input_field.delegate = cell;
            cell.dic = dic;
            
            cell.delete_btn.tag = indexPath.section * 1000 + indexPath.row;
            [cell.delete_btn addTarget:self action:@selector(delete_sku_item:) forControlEvents:(UIControlEventTouchUpInside)];
        }
        
        return cell;
    }else{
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
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.row == self.sku_section_array.count) {
        [self add_sku_section];
    }
}

-(void)delete_section:(UIButton *)sender{
    
    UIAlertController *vc = [UIAlertController alertControllerWithTitle:@"确定删除该sku项吗" message:@"" preferredStyle:(UIAlertControllerStyleAlert)];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"取消" style:(UIAlertActionStyleCancel) handler:nil]];
    [vc addAction:[UIAlertAction actionWithTitle:@"删除" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
        
        [self.sku_section_array removeObjectAtIndex:sender.tag];
        [self.tableview reloadData];
        
        self.sku_modified = YES;
    }]];

    [self presentViewController:vc animated:YES completion:nil];
}

-(void)delete_sku_item:(UIButton *)sender{
    
    UIAlertController *vc = [UIAlertController alertControllerWithTitle:@"确定删除该sku项吗" message:@"" preferredStyle:(UIAlertControllerStyleAlert)];
    
    [vc addAction:[UIAlertAction actionWithTitle:@"取消" style:(UIAlertActionStyleCancel) handler:nil]];
    [vc addAction:[UIAlertAction actionWithTitle:@"删除" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
        
        NSInteger tag = sender.tag;
        
        NSInteger section = floorf(tag / 1000);
        NSInteger row = tag % 1000;
        
        NSDictionary *sku_dic = self.sku_section_array[section];
        NSMutableArray *sku_array = sku_dic[@"sku_item_list"];
        [sku_array removeObjectAtIndex:row];
        [self.tableview reloadData];
        
        self.sku_modified = YES;
        
    }]];
    
    [self presentViewController:vc animated:YES completion:nil];
}

-(void)add_sku_section{
    
    InputFieldPopView *view = [[UINib nibWithNibName:@"InputFieldPopView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
    
    view.completion = ^(NSString * _Nonnull text) {
        
        NSMutableDictionary *sku_dic = @{}.mutableCopy;
        [sku_dic setValue:text forKey:@"title"];
        [sku_dic setValue:self.goods_id forKey:@"goods_id"];
        [sku_dic setValue:@"1" forKey:@"is_sku_section"];
        [sku_dic setValue:@(self.sku_section_array.count) forKey:@"sort_weight"];
        
        [self.sku_section_array addObject:sku_dic];
        [self.tableview reloadData];
        
        self.sku_modified = YES;
    };
    [view showAnimated];
    
}

-(BOOL)textFieldShouldReturn:(UITextField *)textField{
    [textField endEditing:YES];
    return YES;
}

-(void)textFieldDidEndEditing:(UITextField *)textField{
    NSInteger section = textField.tag;
    NSString *text = textField.text;
    
    if (text.length == 0) {
        return;
    }
    
    NSMutableDictionary *sku_dic = self.sku_section_array[section];
    NSMutableArray *sku_item_list = sku_dic[@"sku_item_list"];
    if (sku_item_list == nil) {
        sku_item_list = [NSMutableArray new];
        [sku_dic setValue:sku_item_list forKey:@"sku_item_list"];
    }
    NSMutableDictionary *item_dic = @{}.mutableCopy;
    
    [item_dic setValue:self.goods_id forKey:@"goods_id"];
    [item_dic setValue:text forKey:@"title"];
    [item_dic setValue:@"0" forKey:@"is_sku_section"];
    [item_dic setValue:sku_dic[@"title"] forKey:@"belong_to"];
    [item_dic setValue:@(sku_item_list.count) forKey:@"sort_weight"];
    
    [sku_item_list addObject:item_dic];
    [self.tableview reloadData];
    
    self.sku_modified = YES;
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

- (IBAction)next_step:(id)sender {
    [self.view endEditing:YES];

    if (self.sku_section_array.count == 0) {
        return;
    }
    
    for (NSDictionary *dic in self.sku_section_array) {
        NSArray *sku_item_list = dic[@"sku_item_list"];
        if (sku_item_list.count == 0) {
            return;
        }
    }
    
    if (self.sku_modified) {
        [self post_data];
    }
    
    AddSkuPriceController *vc = [[AddSkuPriceController alloc]init];
    vc.goods_id = self.goods_id;
    vc.sku_section_array = self.sku_section_array;
    vc.sku_price_array = self.sku_price_array;
    
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)post_data{
    NSMutableArray *sku_items = [NSMutableArray new];
    
    NSMutableArray *copy_array = [NSMutableArray new];
    for (NSDictionary *dic in self.sku_section_array) {
        [copy_array addObject:dic.mutableCopy];
    }
    
    for (NSMutableDictionary *dic in copy_array) {
        
        NSArray *sku_item_list = dic[@"sku_item_list"];
        
        [dic removeObjectForKey:@"sku_item_list"]; //remove
        
        [sku_items addObject:dic];
        [sku_items addObjectsFromArray:sku_item_list];
    }
    
    if (sku_items.count > 0) {
        
        NSData *data = [NSJSONSerialization dataWithJSONObject:sku_items options:NSJSONWritingPrettyPrinted error:nil];
        NSString *sku_list_str = [[NSString alloc]initWithData:data encoding:NSUTF8StringEncoding];
        
        [HttpClient GET:@"goods/insert_sku_spec" parameters:@{@"sku_list_str":sku_list_str} success:^(id  _Nonnull json) {
            
            self.sku_modified = NO;
            
        } failure:^(NSError * _Nonnull error) {
            
        }];
    }
}

- (IBAction)popVC:(id)sender {
    
    if (self.sku_modified) {
        
        UIAlertController *vc = [UIAlertController alertControllerWithTitle:@"退出后不会保存本次编辑内容, 您可以选择保存草稿, 以便后续编辑" message:@"" preferredStyle:(UIAlertControllerStyleAlert)];
        
        [vc addAction:[UIAlertAction actionWithTitle:@"直接退出" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
            
            [self.navigationController popViewControllerAnimated:YES];

        }]];
        
        [vc addAction:[UIAlertAction actionWithTitle:@"保存并退出" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
                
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
