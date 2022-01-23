//
//  MyLikeViewController.m
//  Folder
//
//  Created by chen on 2021/5/31.
//  Copyright © 2021 CJ. All rights reserved.
//

#import "MyLikeViewController.h"

#import "MomentImageCell.h"
#import "MomentVideoCell.h"
#import "MomentVRCell.h"

#import "CommentListView.h"
#import "ShopViewController.h"
#import "HttpClient.h"
#import "InteractiveNavigationController.h"
#import "HtmlViewController.h"
#import "ShopTabController.h"


@interface MyLikeViewController ()

@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (nonatomic, strong) NSMutableArray *data_array;
@property (nonatomic, strong) NSDictionary *json_data; //for sorting

@property (nonatomic, strong) CommentListView *comment_list_view;

@end

@implementation MyLikeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"MomentImageCell" bundle:nil] forCellReuseIdentifier:@"MomentImageCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"MomentVideoCell" bundle:nil] forCellReuseIdentifier:@"MomentVideoCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"MomentVRCell" bundle:nil] forCellReuseIdentifier:@"MomentVRCell"];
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
    
    [HttpClient GET:@"user/my_like_list" parameters:params success:^(id json) {
        
        self.json_data = json[@"data"]; //allkeys 无规则 ,所以本地重新排序 todo
        self.data_array = json[@"data"];
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.data_array.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{

    NSDictionary *dic = self.data_array[indexPath.row];
    
    if (dic[@"video"]) { // video_id
        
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

-(void)to_shop_info:(UIButton *)sender{
    
    NSInteger row = sender.tag;
    NSDictionary *shop_dic = self.data_array[row];
    
    ShopTabController *vc = [[ShopTabController alloc]init];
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

- (IBAction)popVC:(id)sender {
    [self.navigationController popViewControllerAnimated:YES];
}
@end
