//
//  ShopMomentsController.m
//  Folder
//
//  Created by chen on 2022/5/10.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "ShopMomentsController.h"

#import "MomentImageCell.h"
#import "MomentVideoCell.h"
#import "HttpClient.h"
#import "HtmlViewController.h"
#import "CommentListView.h"
#import "MomentVRCell.h"
#import "ShopTabController.h"


@interface ShopMomentsController ()<UITableViewDataSource,UITableViewDelegate>
@property (weak, nonatomic) IBOutlet UITableView *tableview;

@property (nonatomic, strong) NSMutableArray *data_array;
@property (nonatomic, strong) CommentListView *comment_list_view;

@end

@implementation ShopMomentsController

-(void)viewDidLoad{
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
    
    [params setValue:self.shop_id forKey:@"user_id"]; //todo 用于分页
    [params setValue:@"0" forKey:@"cursor_id"]; //todo 用于分页

    [HttpClient GET:@"moment/user_moment_list" parameters:params success:^(id json) {
        
        self.data_array = json[@"data"][@"moment_list"];
        [self.tableview reloadData];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.data_array.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = self.data_array[indexPath.row];
    
    if (dic[@"video"]) {
        
        MomentVideoCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MomentVideoCell"];
        
        //[cell fill_view:dic]; //性能待优化
        
        cell.avatar_btn.tag = indexPath.row;
        cell.comment_btn.tag = indexPath.row;
        cell.like_btn.tag = indexPath.row;
        
        [cell.comment_btn addTarget:self action:@selector(show_comment_list:) forControlEvents:(UIControlEventTouchUpInside)];
         
        [cell.like_btn addTarget:self action:@selector(click_like:) forControlEvents:(UIControlEventTouchUpInside)];
        
        return cell;
        
    }else if ([dic[@"vr_id"] boolValue]){
        
        MomentVRCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MomentVRCell"];
         
        [cell fill_view:dic];
        
        cell.avatar_btn.tag = indexPath.row;
        cell.comment_btn.tag = indexPath.row;
        cell.like_btn.tag = indexPath.row;
         
        [cell.like_btn addTarget:self action:@selector(click_like:) forControlEvents:(UIControlEventTouchUpInside)];
        [cell.vr_btn addTarget:self action:@selector(show_vr:) forControlEvents:(UIControlEventTouchUpInside)];
        [cell.comment_btn addTarget:self action:@selector(show_comment_list:) forControlEvents:(UIControlEventTouchUpInside)];

        return cell;
    }else{
        MomentImageCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MomentImageCell"];
        
        [cell fill_view:dic];
        
        cell.like_btn.tag = indexPath.row;
        cell.avatar_btn.tag = indexPath.row;
        cell.comment_btn.tag = indexPath.row;
        
        [cell.like_btn addTarget:self action:@selector(click_like:) forControlEvents:(UIControlEventTouchUpInside)];
        [cell.comment_btn addTarget:self action:@selector(show_comment_list:) forControlEvents:(UIControlEventTouchUpInside)];
        
        return cell;
    }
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

-(void)click_like:(UIButton *)sender{
     
    
}

-(IBAction)popVC:(id)sender{
    [self.navigationController popViewControllerAnimated:YES];
}
@end
