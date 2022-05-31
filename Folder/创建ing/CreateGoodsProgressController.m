//
//  CreateGoodsProgressController.m
//  Folder
//
//  Created by chen on 2022/4/27.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "CreateGoodsProgressController.h"
#import "ProgressStepItemCell.h"
#import "Utils.h"
#import "HttpClient.h"
#import "TextViewController.h"
#import "StepImageUploadController.h"
#import "StepShopInfoController.h"
#import "AddSkuSpecController.h"
#import "GoodsDetailController.h"
#import "ShopViewController.h"
#import "InteractiveNavigationController.h"
#import "AddGoodsAttentionController.h"

@interface CreateGoodsProgressController ()<UITableViewDataSource, UITableViewDelegate>
@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (weak, nonatomic) IBOutlet UIButton *preview_btn;
@property (weak, nonatomic) IBOutlet UIButton *apply_btn;

@property (nonatomic, strong) NSArray *progress_list;
@property (nonatomic, strong) NSDictionary *goods_dic;
@property (nonatomic, strong) NSArray *image_section_list;

@end

@implementation CreateGoodsProgressController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"ProgressStepItemCell" bundle:nil] forCellReuseIdentifier:@"ProgressStepItemCell"];

}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self fetch_data];
}

-(void)fetch_data{
    
    [HttpClient GET:@"goods/get_create_progress" parameters:@{} success:^(id  _Nonnull json) {
        
        self.goods_dic = json[@"data"][@"goods"];
        self.image_section_list = json[@"data"][@"image_section_list"];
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
        vc.config_api = @"config/goods_create_item_config";
        vc.submit_api = @"goods/update_goods_info";
        vc.obj_dic = self.goods_dic;
        
        [self.navigationController pushViewController:vc animated:YES];
    }
    else if ([dic[@"title"] containsString:@"图片"]) {
        StepImageUploadController *vc = [[StepImageUploadController alloc]init];
        vc.section_list = self.image_section_list;
        vc.update_api = @"goods/get_create_progress";
        [self.navigationController pushViewController:vc animated:YES];
    }
    else if ([dic[@"title"] containsString:@"规格"]) {
        AddSkuSpecController *vc = [[AddSkuSpecController alloc]init];
        vc.goods_id = self.goods_dic[@"goods_id"];
        vc.sku_section_array = self.goods_dic[@"sku_spec_list"];
        vc.sku_price_array = self.goods_dic[@"sku_price_list"];
        [self.navigationController pushViewController:vc animated:YES];
    }
    else if ([dic[@"title"] containsString:@"注意事项"]) {
        AddGoodsAttentionController *vc = [[AddGoodsAttentionController alloc]init];
        vc.goods_id = self.goods_dic[@"goods_id"];
        [self.navigationController pushViewController:vc animated:YES];
    }
}

-(IBAction)preview:(id)sender{
    GoodsDetailController *vc = [[GoodsDetailController alloc]init];
    vc.goods_id = self.goods_dic[@"goods_id"];
    [self.navigationController pushViewController:vc animated:YES];
}

-(IBAction)apply:(id)sender{
    
    [HttpClient GET:@"goods/finish_goods_create" parameters:@{@"goods_id":self.goods_dic[@"goods_id"]} success:^(id  _Nonnull json) {
        
        [self.navigationController popViewControllerAnimated:YES];

    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}
@end
