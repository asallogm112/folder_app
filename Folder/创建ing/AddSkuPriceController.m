//
//  AddSkuPriceController.m
//  Folder
//
//  Created by chen on 2021/1/14.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "AddSkuPriceController.h"
 
#import "TextFieldController.h"
#import "AddSkuSpecController.h"
#import "AddSkuGridCell_4.h"
#import "AddSkuGridCell_3.h"
#import "AddSkuGridHeaderCell_4.h"
#import "AddSkuGridHeaderCell_3.h"
#import "Toast.h"
#import "HttpClient.h"

@interface AddSkuPriceController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, strong) UITextField *input_field_price;
@property (nonatomic, strong) UITextField *input_field_stock;

@property (nonatomic, strong) NSMutableDictionary *sku_item_price_dic;

@property (nonatomic, assign) BOOL sku_modified;
@end

@implementation AddSkuPriceController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"AddSkuGridHeaderCell_4" bundle:nil] forCellReuseIdentifier:@"AddSkuGridHeaderCell_4"];
    [self.tableview registerNib:[UINib nibWithNibName:@"AddSkuGridHeaderCell_3" bundle:nil] forCellReuseIdentifier:@"AddSkuGridHeaderCell_3"];

    [self.tableview registerNib:[UINib nibWithNibName:@"AddSkuGridCell_4" bundle:nil] forCellReuseIdentifier:@"AddSkuGridCell_4"];
    [self.tableview registerNib:[UINib nibWithNibName:@"AddSkuGridCell_3" bundle:nil] forCellReuseIdentifier:@"AddSkuGridCell_3"];
}

-(void)setSku_price_array:(NSArray *)sku_price_array{
    _sku_price_array = sku_price_array;
    
    for (NSDictionary *dic in _sku_price_array) {
        NSString *key = dic[@"sku_combine"];
        [self.sku_item_price_dic setValue:dic forKey:key];
    }
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
        
    if (self.sku_section_array.count > 0) {
        NSDictionary *dic = self.sku_section_array[0];
        NSArray *sku_array = dic[@"sku_item_list"];
        
        return sku_array.count + 1; // + 1 = grid header
    }
    return 1;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if (section == 0) {
        return 1;
    }else{
        
        if (self.sku_section_array.count > 1) {
            
            NSDictionary *dic = self.sku_section_array[1];
            NSArray *sku_array = dic[@"sku_item_list"];
            return sku_array.count;
        }
        else{
            
            NSDictionary *dic = self.sku_section_array[0];
            NSArray *sku_array = dic[@"sku_item_list"];
            
            return sku_array.count;
        }
    }
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) { //grid header
        
        if (self.sku_section_array.count > 1) {
            
            AddSkuGridHeaderCell_4 *cell = [tableView dequeueReusableCellWithIdentifier:@"AddSkuGridHeaderCell_4"];
            
            self.input_field_price = cell.input_1;
            self.input_field_stock = cell.input_2;
            [cell.batch_btn addTarget:self action:@selector(fill_batch:) forControlEvents:(UIControlEventTouchUpInside)];
            
            NSDictionary *dic_1 = self.sku_section_array[0];
            NSDictionary *dic_2 = self.sku_section_array[1];

            cell.label_1.text = dic_1[@"title"];
            cell.label_2.text = dic_2[@"title"];
            
            return cell;
        }else{
            
            AddSkuGridHeaderCell_3 *cell = [tableView dequeueReusableCellWithIdentifier:@"AddSkuGridHeaderCell_3"];
            
            self.input_field_price = cell.input_1;
            self.input_field_stock = cell.input_2;
            [cell.batch_btn addTarget:self action:@selector(fill_batch:) forControlEvents:(UIControlEventTouchUpInside)];
            
            NSDictionary *dic = self.sku_section_array[0];
            cell.label_1.text = dic[@"title"];
            
            return cell;
        }
    }else{ //section > 0
        
        if (self.sku_section_array.count > 1) {
            AddSkuGridCell_4 *cell = [tableView dequeueReusableCellWithIdentifier:@"AddSkuGridCell_4"];
            
            //column 1
            NSDictionary *sku_dic_1 = self.sku_section_array[0];
            NSArray *color_array = sku_dic_1[@"sku_item_list"];
            
            NSDictionary *dic = color_array[indexPath.section - 1];
            NSString *white = dic[@"title"];
            cell.label_1.text = white;
            
            //column 2  eg:颜色和尺码 所有的尺码item
            NSDictionary *sku_dic_2 = self.sku_section_array[1];
            NSArray *size_array = sku_dic_2[@"sku_item_list"];
            
            NSDictionary *dic_2 = size_array[indexPath.row];
            NSString *size_41 = dic_2[@"title"];
            cell.label_2.text = size_41;
            
            NSString *key = [NSString stringWithFormat:@"%@,%@",white,size_41];
            
            NSDictionary *model = self.sku_item_price_dic[key];
            cell.input_1.text = model[@"price"];
            cell.input_2.text = model[@"stock"];
            cell.sku_item_price_dic = self.sku_item_price_dic;
             
            if (indexPath.row == 0) {
                cell.label_1.hidden = NO;
                cell.top_line_1.hidden = NO;
            }else{
                cell.label_1.hidden = YES;
                cell.top_line_1.hidden = YES;
            }
             
            if (indexPath.section == [self numberOfSectionsInTableView:tableView] - 1 && indexPath.row == [self tableView:tableView numberOfRowsInSection:indexPath.section] - 1) {
                cell.btm_whole_line.hidden = NO;
            }else{
                cell.btm_whole_line.hidden = YES;
            }
             
            return cell;
        }else{
            AddSkuGridCell_3 *cell = [tableView dequeueReusableCellWithIdentifier:@"AddSkuGridCell_3"];
            
            NSDictionary *sku_dic_1 = self.sku_section_array[0];
            NSArray *color_array = sku_dic_1[@"sku_item_list"];
             
            NSDictionary *white_dic = color_array[indexPath.section - 1];
            NSString *white = white_dic[@"title"];
            cell.label_1.text = white;
            
            NSString *key = [NSString stringWithFormat:@"%@",white];
            
            NSDictionary *model = self.sku_item_price_dic[key];
            cell.input_1.text = model[@"price"];
            cell.input_2.text = model[@"stock"];
            cell.sku_item_price_dic = self.sku_item_price_dic;
            
            if (indexPath.section == [self numberOfSectionsInTableView:tableView] - 1 && indexPath.row == [self tableView:tableView numberOfRowsInSection:indexPath.section] - 1) { //最后一行 底线
                cell.btm_whole_line.hidden = NO;
            }else{
                cell.btm_whole_line.hidden = YES;
            }
            return cell;
        }
    }
} 

-(NSMutableDictionary *)sku_item_price_dic{
    if (_sku_item_price_dic == nil) {
        _sku_item_price_dic = [NSMutableDictionary new];
    }
    return _sku_item_price_dic;
}

-(void)fill_batch:(id)sender{
    
    NSString *price = self.input_field_price.text;
    NSString *stock = self.input_field_stock.text;
    
    if (price.length == 0 && stock.length == 0) {
        return;
    }
    
    self.sku_modified = YES;
    
    if (self.sku_section_array.count == 2) {
        
        NSDictionary *sku_dic_1 = self.sku_section_array[0];
        
        NSArray *color_array = sku_dic_1[@"sku_item_list"];
        
        for (NSDictionary *dic in color_array) { //eg:黑色,白色
            
            NSString *white = dic[@"title"];
            NSDictionary *sku_dic_2 = self.sku_section_array[1]; //if count > 1
            NSArray *size_array = sku_dic_2[@"sku_item_list"];
            
            for (NSDictionary *dic in size_array) { //41 42 43 44
                
                NSString *size_41 = dic[@"title"];
                NSString *key = [NSString stringWithFormat:@"%@,%@",white,size_41];
                NSMutableDictionary *model = self.sku_item_price_dic[key];
                
                if (model) {
                    if (price.length > 0) {
                        model[@"price"] = price;
                    }
                    if (stock.length > 0) {
                        model[@"stock"] = stock;
                    }
                }else{
                    NSMutableDictionary *model = [NSMutableDictionary new];
                    model[@"price"] = price;
                    model[@"stock"] = stock;
                    model[@"sku_combine"] = key;
                    model[@"goods_id"] = self.goods_id;
                    [self.sku_item_price_dic addEntriesFromDictionary:@{key:model}];
                }
            }
        }
    }else if (self.sku_section_array.count == 1) {
        NSDictionary *sku_dic_1 = self.sku_section_array[0];
        
        NSArray *color_array = sku_dic_1[@"sku_item_list"];
        
        for (NSDictionary *dic in color_array) {
            NSString *white = dic[@"title"];

            NSString *key = [NSString stringWithFormat:@"%@",white];
            NSMutableDictionary *model = self.sku_item_price_dic[key];
            
            if (model) {
                if (price.length > 0) {
                    model[@"price"] = price;
                }
                if (stock.length > 0) {
                    model[@"stock"] = stock;
                }
            }else{
                NSMutableDictionary *model = [NSMutableDictionary new];
                model[@"price"] = price;
                model[@"stock"] = stock;
                model[@"goods_id"] = self.goods_id;
                model[@"sku_combine"] = key;
                [self.sku_item_price_dic addEntriesFromDictionary:@{key:model}];
            }
        }
    }
    
    [self.tableview reloadData];
    self.input_field_price.text = @"";
    self.input_field_stock.text = @"";
}

- (IBAction)apply:(id)sender {
    
    [self.view endEditing:YES];
    
    if (self.sku_section_array.count == 2) { //2 个sku
         
        NSDictionary *sku_dic_1 = self.sku_section_array[0];
        NSArray *color_array = sku_dic_1[@"sku_item_list"];
        
        for (NSDictionary *dic in color_array) { //black && white
            
            NSString *white = dic[@"title"];
            NSDictionary *sku_dic_2 = self.sku_section_array[1]; //if count > 1
            NSArray *size_array = sku_dic_2[@"sku_item_list"];
            
            for (NSDictionary *dic in size_array) { //41 42 43
                 
                NSString *size_41 = dic[@"title"];
                
                NSString *key = [NSString stringWithFormat:@"%@,%@",white,size_41];
                NSDictionary *model = self.sku_item_price_dic[key];
                
                if (model == nil || [model[@"price"] intValue] == 0) {
                    NSString *tip = [NSString stringWithFormat:@"请填写 [ %@ %@ ] 的价格",white,size_41];
                    [Toast showWithText:tip inView:self.view];
                    return;
                }
            }
        }
        
    }else if (self.sku_section_array.count == 1) { //1 个sku
        
        NSDictionary *sku_dic_1 = self.sku_section_array[0];
        NSArray *color_array = sku_dic_1[@"sku_item_list"];
         
        for (NSDictionary *dic in color_array) { //black white
            NSString *white = dic[@"title"];
            
            NSString *key = [NSString stringWithFormat:@"%@",white];
            
            NSDictionary *model = self.sku_item_price_dic[key];
            if (model == nil || model[@"price"] == nil) {
                
                NSString *tip = [NSString stringWithFormat:@"请填写 [ %@ ] 的价格",white];
                [Toast showWithText:tip inView:self.view];
                return;
            }
        }
    }
    
    NSMutableArray *vcs = self.navigationController.viewControllers.mutableCopy;
    for (UIViewController *vc in vcs) {
        if ([vc isKindOfClass:[AddSkuSpecController class]]) {
            [vcs removeObject:vc];
            break;
        }
    }
    [self.navigationController setViewControllers:vcs animated:YES];
    [self.navigationController popViewControllerAnimated:YES];
    
    [self post_data];
}

-(void)post_data{
    
    NSArray *price_array = self.sku_item_price_dic.allValues;
    self.sku_price_array = price_array;
    
    NSData *data = [NSJSONSerialization dataWithJSONObject:price_array options:NSJSONWritingPrettyPrinted error:nil];
    
    NSString *sku_price_str = [[NSString alloc]initWithData:data encoding:NSUTF8StringEncoding];
    
    [HttpClient GET:@"goods/insert_sku_price" parameters:@{@"sku_price_str":sku_price_str} success:^(id  _Nonnull json) {
            
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self.view endEditing:YES];
}

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [self.view endEditing:YES];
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
