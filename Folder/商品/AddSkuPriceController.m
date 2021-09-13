//
//  AddSkuPriceController.m
//  Folder
//
//  Created by chen on 2021/1/14.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "AddSkuPriceController.h"
 
#import "KeyValueTableCell.h"
#import "TextFieldController.h"
#import "AddSkuSpecController.h"
#import "AddSkuGridCell_4.h"
#import "AddSkuGridCell_3.h"
#import "AddSkuGridHeaderCell_4.h"
#import "AddSkuGridHeaderCell_3.h"
#import "SkuSpecModel.h"
#import "Toast.h"

@interface AddSkuPriceController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, strong) UITextField *input_field_price;
@property (nonatomic, strong) UITextField *input_field_stock;

@property (nonatomic, strong) NSMutableDictionary *sku_item_price_dic;
@end

@implementation AddSkuPriceController

- (void)viewDidLoad {
    [super viewDidLoad];
      
    [self.tableview registerNib:[UINib nibWithNibName:@"KeyValueTableCell" bundle:nil] forCellReuseIdentifier:@"KeyValueTableCell"];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"AddSkuGridHeaderCell_4" bundle:nil] forCellReuseIdentifier:@"AddSkuGridHeaderCell_4"];
    [self.tableview registerNib:[UINib nibWithNibName:@"AddSkuGridHeaderCell_3" bundle:nil] forCellReuseIdentifier:@"AddSkuGridHeaderCell_3"];

    [self.tableview registerNib:[UINib nibWithNibName:@"AddSkuGridCell_4" bundle:nil] forCellReuseIdentifier:@"AddSkuGridCell_4"];
    [self.tableview registerNib:[UINib nibWithNibName:@"AddSkuGridCell_3" bundle:nil] forCellReuseIdentifier:@"AddSkuGridCell_3"];
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
     
    if (self.sku_spec_array.count > 0) {
        NSString *title = self.sku_spec_array[0];
        NSArray *array = self.sku_item_array_dic[title];
        
        return array.count + 1; // + 1 = grid header
    }
    return 0;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    if (section == 0) {
        return 1;
    }else{
        if (self.sku_spec_array.count >= 2) {
            
            NSString *size = self.sku_spec_array[1];
            NSArray *size_array = self.sku_item_array_dic[size];
            if (size_array.count > 0) {
                return size_array.count;
            }
        }
        return 1;
    }
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) { //grid header
        
        if (self.sku_spec_array.count > 1) {
            
            AddSkuGridHeaderCell_4 *cell = [tableView dequeueReusableCellWithIdentifier:@"AddSkuGridHeaderCell_4"];
            
            self.input_field_price = cell.input_1;
            self.input_field_stock = cell.input_2;
            [cell.batch_btn addTarget:self action:@selector(fill_batch:) forControlEvents:(UIControlEventTouchUpInside)];
            
            cell.label_1.text = self.sku_spec_array[0];
            cell.label_2.text = self.sku_spec_array[1];
            
            return cell;
        }else{
            
            AddSkuGridHeaderCell_3 *cell = [tableView dequeueReusableCellWithIdentifier:@"AddSkuGridHeaderCell_3"];
            
            self.input_field_price = cell.input_1;
            self.input_field_stock = cell.input_2;
            [cell.batch_btn addTarget:self action:@selector(fill_batch:) forControlEvents:(UIControlEventTouchUpInside)];
            
            cell.label_1.text = self.sku_spec_array[0];
            
            return cell;
        }
    }else{
        
        if (self.sku_spec_array.count > 1) {
            AddSkuGridCell_4 *cell = [tableView dequeueReusableCellWithIdentifier:@"AddSkuGridCell_4"];
            
            //column 1
            NSString *color = self.sku_spec_array[0];
            NSArray *color_array = self.sku_item_array_dic[color];
            
            NSString *white = color_array[indexPath.section - 1];
            cell.label_1.text = white;
            
            //column 2  eg:颜色和尺码 所有的尺码item
            NSString *size = self.sku_spec_array[1];
            NSArray *size_array = self.sku_item_array_dic[size];
            
            NSString *size_41 = size_array[indexPath.row];
            cell.label_2.text = size_41;
            
            NSString *key = [NSString stringWithFormat:@"%@+%@",white,size_41];
            
            SkuPriceModel *model = self.sku_item_price_dic[key];
            cell.input_1.text = model.price;
            cell.input_2.text = model.stock;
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
            
            NSString *color = self.sku_spec_array[0];
            NSArray *color_array = self.sku_item_array_dic[color];
             
            NSString *white = color_array[indexPath.section - 1];
            cell.label_1.text = white;
            
            NSString *key = [NSString stringWithFormat:@"%@",white];
            
            SkuPriceModel *model = self.sku_item_price_dic[key];
            cell.input_1.text = model.price;
            cell.input_2.text = model.stock;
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
    
    if (self.sku_spec_array.count == 2) {
        
        NSString *color = self.sku_spec_array[0];
        
        NSArray *color_array = self.sku_item_array_dic[color];
        
        for (NSString *white in color_array) { //eg:黑色,白色
            
            NSString *size = self.sku_spec_array[1]; //if count > 1
            
            NSArray *size_array = self.sku_item_array_dic[size];
            
            for (NSString *size_41 in size_array) { //41 42 43 44
                
                NSString *key = [NSString stringWithFormat:@"%@+%@",white,size_41];
                SkuPriceModel *model = self.sku_item_price_dic[key];
                
                if (model) {
                    if (price.length > 0) {
                        model.price = price;
                    }
                    if (stock.length > 0) {
                        model.stock = stock;
                    }
                }else{
                    SkuPriceModel *model = [SkuPriceModel new];
                    model.price = price;
                    model.stock = stock;
                    model.sku_combine = key;
                    [self.sku_item_price_dic addEntriesFromDictionary:@{key:model}];
                }
            }
        }
    }else if (self.sku_spec_array.count == 1) {
        
    }
    
    [self.tableview reloadData];
    self.input_field_price.text = @"";
    self.input_field_stock.text = @"";
}

- (IBAction)apply:(id)sender {
    
    [self.view endEditing:YES];
    
    if (self.sku_spec_array.count == 2) { //2 个sku
         
        NSString *color = self.sku_spec_array[0];
        NSArray *color_array = self.sku_item_array_dic[color];
        
        for (NSString *white in color_array) { //black && white
             
            NSString *size = self.sku_spec_array[1];
            NSArray *size_array = self.sku_item_array_dic[size];
            
            for (NSString *size_41 in size_array) { //41 42 43
                 
                NSString *key = [NSString stringWithFormat:@"%@+%@",white,size_41];
                SkuPriceModel *model = self.sku_item_price_dic[key];
                
                if (model == nil || model.price.length == 0) {
                    NSString *tip = [NSString stringWithFormat:@"请填写 %@ %@ 的价格",white,size_41];
                    [Toast showWithText:tip inView:self.view];
                    return;
                }
            }
        }
        
    }else if (self.sku_spec_array.count == 1) { //1 个sku
        
        NSString *color = self.sku_spec_array[0];
        NSArray *color_array = self.sku_item_array_dic[color];
         
        for (NSString *white in color_array) { //black white
            
            NSString *key = [NSString stringWithFormat:@"%@",white];
            
            SkuPriceModel *model = self.sku_item_price_dic[key];
            if (model == nil || model.price.length == 0) {
                
                NSString *tip = [NSString stringWithFormat:@"请填写 %@ 的价格",white];
                [Toast showWithText:tip inView:self.view];
                return;
            }
        }
    }
    
    if (self.callbackBlock) {
        self.callbackBlock(self.sku_spec_array, self.sku_item_array_dic,self.sku_item_price_dic);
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
}

-(void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self.view endEditing:YES];
}

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    [self.view endEditing:YES];
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

@end
