//
//  GoodsCollectionController.m
//  Folder
//
//  Created by chen on 2021/5/19.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "GoodsCollectionController.h"
#import "GoodsCollectionCell.h"
#import "GoodsDetailController.h"
#import "ImagesDetailController.h"
#import "VideoDetailController.h"
#import "HttpClient.h"

@interface GoodsCollectionController ()<UITableViewDataSource,UITableViewDelegate>
@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (strong, nonatomic) NSMutableArray *dataArray;
@end

@implementation GoodsCollectionController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"GoodsCollectionCell" bundle:nil] forCellReuseIdentifier:@"GoodsCollectionCell"];
    
    [self fetch_data];
}

-(void)fetch_data{
    
    [HttpClient GET:@"user/collection_list" parameters:@{} success:^(id  _Nonnull json) {
        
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
    
    GoodsCollectionCell *cell = [tableView dequeueReusableCellWithIdentifier:@"GoodsCollectionCell"];
    
    [cell fill_view:dic];
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = self.dataArray[indexPath.row];
    NSDictionary *goods_dic = dic[@"goods"];
    
    //detail vc type
    int detail_vc_type = [goods_dic[@"detail_vc_type"] intValue];
    
    if (detail_vc_type == 0) { //images
        
        ImagesDetailController *vc = [[ImagesDetailController alloc]init];
        vc.goods_id = goods_dic[@"goods_id"];
        [self.navigationController pushViewController:vc animated:YES];
        
    }else if (detail_vc_type == 1) { //video
    
        VideoDetailController *vc = [[VideoDetailController alloc]init];
        vc.goods_id = goods_dic[@"goods_id"];
        [self.navigationController pushViewController:vc animated:YES];
        
    }else if (detail_vc_type == 2) { //traditional
        
        GoodsDetailController *vc = [[GoodsDetailController alloc]init];
        vc.goods_id = goods_dic[@"goods_id"];
        [self.navigationController pushViewController:vc animated:YES];
    }
}

-(NSMutableArray *)dataArray{
    if (_dataArray == nil) {
        _dataArray = [NSMutableArray new];
    }
    return _dataArray;
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
@end
