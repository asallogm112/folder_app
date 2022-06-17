//
//  MomentViewController.m
//  Nearby
//
//  Created by chen on 2020/3/16.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "MomentViewController.h"
#import "MomentImageCell.h"
#import "MomentVideoCell.h"
#import "OkHttp.h"
#import "InteractiveNavigationController.h"
#import "PostMomentController.h"
#import "SwitchDistrictView.h"
#import "UserEntity.h"
#import "AuthLoginViewController.h"
#import "ShopViewController.h"
#import "CommentListView.h"
#import "MomentVRCell.h"
#import "HtmlViewController.h"
#import "UserPageController.h"
#import "ShopTabController.h"
#import "ShopViewController_v2.h"
#import "MomentLiveStreamCell.h"


@interface MomentViewController ()<UITableViewDataSource,UITableViewDelegate>

@property (nonatomic, strong) SwitchDistrictView *switch_view;

@property (nonatomic, strong) NSMutableArray *data_array;
@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (nonatomic, strong) CommentListView *comment_list_view;

@property (weak, nonatomic) IBOutlet UIView *navi_view;

@end

@implementation MomentViewController

-(void)viewDidLoad{
    [super viewDidLoad];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"MomentImageCell" bundle:nil] forCellReuseIdentifier:@"MomentImageCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"MomentVideoCell" bundle:nil] forCellReuseIdentifier:@"MomentVideoCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"MomentVRCell" bundle:nil] forCellReuseIdentifier:@"MomentVRCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"MomentLiveStreamCell" bundle:nil] forCellReuseIdentifier:@"MomentLiveStreamCell"];
    
    self.tableview.estimatedRowHeight = UIScreen.mainScreen.bounds.size.height/2;
}

-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    if (self.data_array.count >= 0) { // == 0
        [self fetch_data];
    } 
}

-(void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    [_switch_view hideAnimated]; //_避免懒加载
}

-(void)fetch_data{
    
    NSMutableDictionary *params = @{}.mutableCopy;
    [params setValue:@"0" forKey:@"cursor_id"]; //todo 用于分页
    [params setValue:@"0" forKey:@"id"];
    
    [OkHttp GET:@"moment/recommend_moment_list" parameters:params success:^(id json) {
        
        self.data_array = json[@"data"];
        [self.tableview reloadData];
        
        [self handleVideoCell];
        
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(void)handleVideoCell{
    
    NSArray *cells = self.tableview.visibleCells;
    
    bool isPlaying = NO;
    for (UITableViewCell *cell in cells) {
        
        if ([cell isKindOfClass:[MomentLiveStreamCell class]]) {
            
            MomentLiveStreamCell *videoCell = (MomentLiveStreamCell *)cell;

            CGRect frame = cell.frame;
            
            if(self.tableview.contentOffset.y <= frame.origin.y + 80){
                if (isPlaying == NO) {
                    isPlaying = YES;
                    [videoCell startPlaying];
                }else{
                    [videoCell stopPlaying];
                }
            }else{
                [videoCell stopPlaying];
            }
        }
    }
}

-(void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate{
    if (!decelerate) {
        [self handleVideoCell];
    }
}

-(void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView{
    [self handleVideoCell];
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.data_array.count;
}

-(void)tableView:(UITableView *)tableView didEndDisplayingCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath{
    
    if ([cell isKindOfClass:[MomentLiveStreamCell class]]) {
        MomentLiveStreamCell *videoCell = (MomentLiveStreamCell *)cell;
        [videoCell stopPlaying];
    }
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = self.data_array[indexPath.row];
    
    if (dic[@"video"]) {
        
        MomentVideoCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MomentVideoCell"];
        
        //[cell fill_view:dic]; //性能待优化
        
        cell.avatar_btn.tag = indexPath.row;
        cell.comment_btn.tag = indexPath.row;
        cell.like_btn.tag = indexPath.row;
        
        [cell.avatar_btn addTarget:self action:@selector(to_shop_info:) forControlEvents:(UIControlEventTouchUpInside)];
        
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
        [cell.avatar_btn addTarget:self action:@selector(to_shop_info:) forControlEvents:(UIControlEventTouchUpInside)];
        [cell.comment_btn addTarget:self action:@selector(show_comment_list:) forControlEvents:(UIControlEventTouchUpInside)];

        return cell;
    }
    else if ([dic[@"live_id"] boolValue]){
        
        MomentLiveStreamCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MomentLiveStreamCell"];
        
        [cell fill_view:dic];
        return cell;
    }
    else{
        MomentImageCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MomentImageCell"];
        
        [cell fill_view:dic];
        
        cell.like_btn.tag = indexPath.row;
        cell.avatar_btn.tag = indexPath.row;
        cell.comment_btn.tag = indexPath.row;
        
        [cell.like_btn addTarget:self action:@selector(click_like:) forControlEvents:(UIControlEventTouchUpInside)];
        [cell.avatar_btn addTarget:self action:@selector(to_shop_info:) forControlEvents:(UIControlEventTouchUpInside)];
        [cell.comment_btn addTarget:self action:@selector(show_comment_list:) forControlEvents:(UIControlEventTouchUpInside)];
        
        return cell;
    }
} 

-(void)to_shop_info:(UIButton *)sender{
    
    NSInteger row = sender.tag;
    NSDictionary *dic = self.data_array[row];

    if (dic[@"shop"]) {
        
//        ShopTabController *vc = [[ShopTabController alloc]init];
        
        ShopViewController_v2 *vc = [[ShopViewController_v2 alloc]init];
        vc.shop_id = dic[@"shop"][@"shop_id"];

        InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
        [self presentViewController:navi animated:YES completion:nil];
    }else{
        UserPageController *vc = [[UserPageController alloc]init];
        vc.user_id = dic[@"user"][@"user_id"];
        [self.navigationController pushViewController:vc animated:YES];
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

- (IBAction)switchDistrict:(id)sender {
     
    if (self.switch_view.superview) {
        [self.switch_view hideAnimated];
    }else{
        [self.view insertSubview:self.switch_view belowSubview:self.navi_view];
        [self.switch_view showAnimated];
    }
}

- (IBAction)post_moment:(id)sender {
    
    if (self.switch_view.superview) {
        [self.switch_view hideAnimated];
    }
    if (UserEntity.isLogin == NO) {
        
        AuthLoginViewController *vc = [[AuthLoginViewController alloc]init];
        InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
        [self presentViewController:navi animated:YES completion:nil];
        
    }else{
        PostMomentController *vc=[[PostMomentController alloc]init];
        InteractiveNavigationController *navi = [[InteractiveNavigationController alloc]initWithRootViewController:vc];
        [self presentViewController:navi animated:YES completion:nil];
    }
}

-(SwitchDistrictView *)switch_view{
    if (_switch_view == nil) {
        _switch_view = [[UINib nibWithNibName:@"SwitchDistrictView" bundle:nil] instantiateWithOwner:nil options:nil].firstObject;
        _switch_view.frame = self.tableview.frame;
    }
    return _switch_view;
}

@end
