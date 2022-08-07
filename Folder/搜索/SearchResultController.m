//
//  SearchResultController.m
//  Folder
//
//  Created by chen on 2022/7/3.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "SearchResultController.h"
#import "OkHttp.h"
#import "ShopGoodsCell.h"
#import "SearchShopTableCell.h"
#import "SearchShopTableCell_VR.h"
#import "ShopViewController_v2.h"

@interface SearchResultController ()<UITableViewDataSource,                                    UITableViewDelegate,UITextFieldDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UITextField *text_field;

@property (nonatomic, strong) NSMutableArray *dataArray;
@end

@implementation SearchResultController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"SearchShopTableCell" bundle:nil] forCellReuseIdentifier:@"SearchShopTableCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"SearchShopTableCell_VR" bundle:nil] forCellReuseIdentifier:@"SearchShopTableCell_VR"];
    
    self.text_field.text = self.field.text;
    
    CGFloat height = UIScreen.mainScreen.bounds.size.height;
    self.tableview.estimatedRowHeight = height / 2;
    
    [self fetch_data];
}

-(void)fetch_data{
    
    [OkHttp GET:@"search/keywords" parameters:@{@"keywords":self.field.text} success:^(id  _Nonnull json) {
        
        NSArray *data = json[@"data"];
        
        [self.dataArray addObjectsFromArray:data];
        
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
            
    }];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    return self.dataArray.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
        
    NSDictionary *dic = self.dataArray[indexPath.row];
    
    if (dic[@"vr_image_list"]) {
        SearchShopTableCell_VR *cell = [tableView dequeueReusableCellWithIdentifier:@"SearchShopTableCell_VR"];
        
        [cell fill_view:dic];
        return cell;
    }else{
        
        SearchShopTableCell *cell = [tableView dequeueReusableCellWithIdentifier:@"SearchShopTableCell"];
        
        [cell fill_view:dic];
        
        return cell;
    }
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = self.dataArray[indexPath.row];
    
    ShopViewController_v2 *vc = [[ShopViewController_v2 alloc]init];
    vc.shop_id = dic[@"shop_id"];
    [self.navigationController pushViewController:vc animated:YES];
}

-(BOOL)textFieldShouldBeginEditing:(UITextField *)textField{
    
    [self.navigationController popViewControllerAnimated:NO];
    return YES;
}

-(BOOL)textFieldShouldClear:(UITextField *)textField{
    
    _field.text = @"";
    [self.navigationController popViewControllerAnimated:NO];

    return YES;
}

-(NSMutableArray *)dataArray{
    if (_dataArray == nil) {
        _dataArray = [NSMutableArray new];
    }
    return _dataArray;
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:NO];
}
@end
