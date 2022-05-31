//
//  ShopCreateProgressController.m
//  Folder
//
//  Created by chen on 2022/4/23.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "ShopCreateProgressController.h"
#import "ProgressStepItemCell.h"
#import "StepShopInfoController.h"
#import "StepShopLocationController.h"
#import "StepImageUploadController.h"
#import "HttpClient.h"
#import "Utils.h"
#import "ShopViewController.h"
#import "InteractiveNavigationController.h"

@interface ShopCreateProgressController ()<UITableViewDataSource, UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UIButton *preview_btn;
@property (weak, nonatomic) IBOutlet UIButton *apply_btn;

@property (nonatomic, strong) NSArray *progress_list;
@property (nonatomic, strong) NSDictionary *shop_dic;
@property (nonatomic, strong) NSArray *section_list;

@end

@implementation ShopCreateProgressController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"ProgressStepItemCell" bundle:nil] forCellReuseIdentifier:@"ProgressStepItemCell"];
    
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self fetch_data];
}

-(void)fetch_data{
    
    [HttpClient GET:@"shop/get_create_progress" parameters:nil success:^(id  _Nonnull json) {
        
        self.shop_dic = json[@"data"][@"shop"];
        self.section_list = json[@"data"][@"image_section_list"];
        self.progress_list = json[@"data"][@"progress_list"];
        
        [self.tableview reloadData];
        
        BOOL all_finished = YES;
        for (NSDictionary *dic in self.progress_list) {
            BOOL required = [dic[@"required"] boolValue];
            if (required) {
                BOOL finished = [dic[@"finished"] boolValue];
                if (finished == NO) {
                    all_finished = NO;
                    break;
                }
            }
        }
        
        if (all_finished) {
            self.preview_btn.userInteractionEnabled = YES;
            [self.preview_btn setBackgroundColor:[UIColor colorWithRed:56/255.0 green:130/255.0 blue:136/255.0 alpha:1]];
            
            self.apply_btn.userInteractionEnabled = YES;
            [self.apply_btn setBackgroundColor:[UIColor colorWithRed:215/255.0 green:96/255.0 blue:84/255.0 alpha:1]];
        }else{
            self.preview_btn.userInteractionEnabled = NO;
            [self.preview_btn setBackgroundColor:[UIColor groupTableViewBackgroundColor]];
            
            self.apply_btn.userInteractionEnabled = NO;
            [self.apply_btn setBackgroundColor:[UIColor groupTableViewBackgroundColor]];
        }
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
    
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    return self.progress_list.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    NSDictionary *dic = self.progress_list[indexPath.row];

    ProgressStepItemCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ProgressStepItemCell"];
        
    cell.title_label.text = dic[@"title"];
    cell.status_label.text = dic[@"status"];
    
    if (dic[@"title_color"]) {
        cell.title_label.textColor = [Utils hexColor:dic[@"title_color"]];
    }
    
    if (dic[@"status_color"]) {
        cell.status_label.textColor = [Utils hexColor:dic[@"status_color"]];
    }
    
    cell.required_label.text = dic[@"required_title"];

    if (dic[@"required_color"]) {
        cell.required_label.textColor = [Utils hexColor:dic[@"required_color"]];
    }
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = self.progress_list[indexPath.row];
    if ([dic[@"title"] containsString:@"信息"]) {
        
        StepShopInfoController *vc = [[StepShopInfoController alloc]init];
        vc.obj_dic = self.shop_dic;
        vc.config_api = @"config/shop_create_item_config";
        vc.submit_api = @"shop/update_shop_info";
        
        [self.navigationController pushViewController:vc animated:YES];
    }
    else if ([dic[@"title"] containsString:@"位置"]) {
        
        StepShopLocationController *vc = [[StepShopLocationController alloc]init];
        vc.shop_dic = self.shop_dic;
        
        [self.navigationController pushViewController:vc animated:YES];
    }
    else if ([dic[@"title"] containsString:@"实景"]) {
        
        StepImageUploadController *vc = [[StepImageUploadController alloc]init];
        vc.section_list = self.section_list;
        vc.update_api = @"shop/get_create_progress";
        [self.navigationController pushViewController:vc animated:YES];
    }
}

-(IBAction)preview:(id)sender{
    ShopViewController *vc = [[ShopViewController alloc]init];
    
    InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
    
    [self presentViewController:navi animated:YES completion:nil];
}

-(IBAction)apply:(id)sender{
    [HttpClient GET:@"shop/finish_shop_create" parameters:@{@"goods_id":self.shop_dic[@"shop_id"]} success:^(id  _Nonnull json) {
        
        [self.navigationController popViewControllerAnimated:YES];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}
@end
