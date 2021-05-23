//
//  MomentPageController.m
//  Folder
//
//  Created by chen on 2021/3/25.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "MomentPageController.h"

#import "MomentImageCell.h"
#import "MomentVideoCell.h"
#import "ImageCollectionCell.h"
#import "HttpClient.h"
#import <SDWebImage.h>
#import "InteractiveNavigationController.h"
#import "PostMomentController.h"
#import "SwitchDistrictView.h"
#import "UserEntity.h"
#import "AuthLoginViewController.h"
#import "ShopViewController.h"
#import "CommentListView.h"
#import "MomentVRCell.h"
#import "HtmlViewController.h"
#import "MomentPageHeaderCell.h"


@interface MomentPageController ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (nonatomic, strong) NSMutableArray *data_array;
@property (nonatomic, strong) NSDictionary *json_data; //for sorting

@property (nonatomic, strong) CommentListView *comment_list_view;
@property (weak, nonatomic) IBOutlet UIView *navi_view;
@property (weak, nonatomic) IBOutlet UIButton *back_btn;

@end

@implementation MomentPageController

-(void)viewDidLoad{
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"MomentImageCell" bundle:nil] forCellReuseIdentifier:@"MomentImageCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"MomentVideoCell" bundle:nil] forCellReuseIdentifier:@"MomentVideoCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"MomentVRCell" bundle:nil] forCellReuseIdentifier:@"MomentVRCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"MomentPageHeaderCell" bundle:nil] forCellReuseIdentifier:@"MomentPageHeaderCell"];

}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    if (self.data_array.count == 0) {
        [self fetch_data];
    }
}

-(void)fetch_data{
    
    NSMutableDictionary *params = @{}.mutableCopy;
    [params addEntriesFromDictionary:@{@"id":@"0"}];
    [params addEntriesFromDictionary:@{@"user_id":[NSString stringWithString:self.user_id]}];
    
    [HttpClient GET:@"moment/moment_list" parameters:params success:^(id json) {
        
        self.json_data = json[@"data"]; //allkeys 无规则 ,所以本地重新排序 todo
        self.data_array = json[@"data"];
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 2;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    
    if (section == 0) {
        return 1;
    }
    return self.data_array.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if (indexPath.section == 0) {
        
        MomentPageHeaderCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MomentPageHeaderCell"];

        [cell fill_view:@{}];
        return cell;
        
    }else{
        
        NSDictionary *dic = self.data_array[indexPath.row];
        
        if (dic[@"video_url"]) { // video_url
            
            MomentVideoCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MomentVideoCell"];
            
            [cell fill_view:dic];
            
            cell.avatar_btn.tag = indexPath.row;
            cell.comment_btn.tag = indexPath.row;
            cell.like_btn.tag = indexPath.row;
            
            [cell.avatar_btn addTarget:self action:@selector(to_shop_info:) forControlEvents:(UIControlEventTouchUpInside)];
            
            [cell.comment_btn addTarget:self action:@selector(show_comment_list:) forControlEvents:(UIControlEventTouchUpInside)];
             
            [cell.like_btn addTarget:self action:@selector(like:) forControlEvents:(UIControlEventTouchUpInside)];
            
            return cell;
            
        }else if ([dic[@"is_vr"] boolValue]){ // is_vr
            
            MomentVRCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MomentVRCell"];
             
            [cell fill_view:dic];
            
            cell.avatar_btn.tag = indexPath.row;
            cell.comment_btn.tag = indexPath.row;
            cell.like_btn.tag = indexPath.row;
            
            [cell.avatar_btn addTarget:self action:@selector(to_shop_info:) forControlEvents:(UIControlEventTouchUpInside)];
            
            [cell.comment_btn addTarget:self action:@selector(show_comment_list:) forControlEvents:(UIControlEventTouchUpInside)];
             
            [cell.like_btn addTarget:self action:@selector(like:) forControlEvents:(UIControlEventTouchUpInside)];
            
            [cell.vr_btn addTarget:self action:@selector(show_vr:) forControlEvents:(UIControlEventTouchUpInside)];
            
            return cell;
        }else{ // image
            MomentImageCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MomentImageCell"];
            
            [cell fill_view:dic];
            
            cell.avatar_btn.tag = indexPath.row;
            cell.comment_btn.tag = indexPath.row;
            cell.like_btn.tag = indexPath.row;
            
            [cell.avatar_btn addTarget:self action:@selector(to_shop_info:) forControlEvents:(UIControlEventTouchUpInside)];
            
            [cell.comment_btn addTarget:self action:@selector(show_comment_list:) forControlEvents:(UIControlEventTouchUpInside)];
             
            [cell.like_btn addTarget:self action:@selector(like:) forControlEvents:(UIControlEventTouchUpInside)];
            
            return cell;
        }
    }
}

-(void)to_shop_info:(UIButton *)sender{
    
    NSInteger row = sender.tag;
    NSDictionary *shop_dic = self.data_array[row];
    
    ShopViewController *vc = [[ShopViewController alloc]init];
    vc.shop_id = shop_dic[@"shop_id"];
    
    InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
    [self presentViewController:navi animated:YES completion:nil];
}

-(void)show_vr:(UIButton *)sender{
//    NSInteger row = sender.tag;
//    NSDictionary *dic = self.data_array[row];
    
    HtmlViewController *vc = [[HtmlViewController alloc]init];
    vc.html_url = @"https://realsee.com/lianjia/vdrj5DR6qdXDq8Oe/kRmPjrQJyQoAIAIMhATnO6DHDJ9xnKB7/?isnewimsdk=100";
    [self.navigationController pushViewController:vc animated:YES];
}

-(void)show_comment_list:(UIButton *)sender{
    
    NSDictionary *item = self.data_array[sender.tag];
     
    self.comment_list_view.moment_id = item[@"moment_id"];
    self.comment_list_view.publisher_id = item[@"user_id"];
    self.comment_list_view.title_label.text = [NSString stringWithFormat:@"%@条评论",item[@"comments_count"]];
    
    [self.comment_list_view showAnimated];
}

-(CommentListView *)comment_list_view{
    if (_comment_list_view == nil) {
        CommentListView *view =[[UINib nibWithNibName:@"CommentListView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
        _comment_list_view = view;
    }
    return _comment_list_view;
}

-(void)like:(UIButton *)sender{ //duet
    
}

-(void)scrollViewDidScroll:(UIScrollView *)scrollView{
    CGFloat y = scrollView.contentOffset.y;
    
    CGFloat alpha = (y - 120 - 10)/10.0;
    self.navi_view.alpha = alpha;
    
    if (alpha >= 1) {
        [self.back_btn setImage:[UIImage imageNamed:@"back_black_12_24"] forState:(UIControlStateNormal)];
    }else{
        [self.back_btn setImage:[UIImage imageNamed:@"back_white_24"] forState:(UIControlStateNormal)];
    }
}

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
@end
