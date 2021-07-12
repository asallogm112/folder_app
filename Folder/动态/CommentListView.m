//
//  CommentListView.m
//  Folder
//
//  Created by chen on 2020/5/14.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "CommentListView.h"
#import "CommentListCell.h"
#import "CommentFooterView.h"
#import "PostCommentView.h"
#import "HttpClient.h"
#import "ChatViewController.h"
#import "Toast.h"
#import "UserEntity.h"
#import "ReportFeedbackController.h"

@interface CommentListView ()<UIGestureRecognizerDelegate,UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UIView *main_view;
@property (weak, nonatomic) IBOutlet UITableView *tableview;
@property (nonatomic, assign) CGPoint beginPoint;
@property (nonatomic, assign) BOOL scrollViewDragging;

@property (weak, nonatomic) IBOutlet UIButton *close_btn;
@property (nonatomic, strong) NSMutableArray *data_array;
@property (weak, nonatomic) IBOutlet UILabel *inputted_label;

@end

@implementation CommentListView

-(void)awakeFromNib{
    [super awakeFromNib];
    self.frame = UIScreen.mainScreen.bounds;
     
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc]initWithTarget:self action:@selector(handlePan:)];
    pan.delegate = self; 
    [self.main_view addGestureRecognizer:pan];
    
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc]initWithTarget:self action:@selector(handleLongPress:)];
    longPress.delegate = self;
    [self.tableview addGestureRecognizer:longPress];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"CommentListCell" bundle:nil] forCellReuseIdentifier:@"CommentListCell"];
    [self.tableview registerNib:[UINib nibWithNibName:@"CommentFooterView" bundle:nil] forHeaderFooterViewReuseIdentifier:@"CommentFooterView"];
}

-(void)setMoment_id:(NSString *)moment_id{
    if ([_moment_id isEqualToString:moment_id] == NO) {
        _moment_id = moment_id;
        [self.data_array removeAllObjects];
        [self.tableview reloadData];
        [self fetch_data];
    }
}

-(void)fetch_data{
    
    NSMutableDictionary *params = [NSMutableDictionary new];
    [params setValue:self.moment_id forKey:@"moment_id"];
    if (self.reply_to_cid) {
        [params setValue:self.reply_to_cid forKey:@"reply_to_cid"];
    }
    
    [HttpClient GET:@"moment/comment_list" parameters:params success:^(id  _Nonnull json) {
        NSArray *data = json[@"data"];
        [self.data_array addObjectsFromArray:data];
        [self.tableview reloadData];
    } failure:^(NSError * _Nonnull error) {
        
    }];
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return self.data_array.count;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{ //评论的评论
    return 1;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    CommentListCell *cell = [tableView dequeueReusableCellWithIdentifier:@"CommentListCell"];
     
    NSDictionary *dic = self.data_array[indexPath.section];
    
    cell.publisher_id = self.publisher_id;
    [cell fill_view:dic];
    
    return cell;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 0.01f;
}

-(CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    NSDictionary *model = self.data_array[section];
    
    if (model[@"reply_total"] == nil || [model[@"reply_total"] intValue] <= 0) {
        return 0.1;
    }
    return 34;
}

-(UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section{
    NSDictionary *model = self.data_array[section];
    
    if (model[@"reply_total"] == nil || [model[@"reply_total"] intValue] <= 0) {
        return nil;
    }
    CommentFooterView *footer = [tableView dequeueReusableHeaderFooterViewWithIdentifier:@"CommentFooterView"];
    
    footer.replied_btn.tag = section;
    
    NSString *title = [NSString stringWithFormat:@"共%@条回复",model[@"reply_total"]];
    footer.replied_btn.titleLabel.text = title;
    [footer.replied_btn setTitle:title forState:(UIControlStateNormal)];
    
    [footer.replied_btn addTarget:self action:@selector(show_reply_list:) forControlEvents:(UIControlEventTouchUpInside)];
    
    return footer;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{ //评论 ->评论
    NSDictionary *model = self.data_array[indexPath.section];
    
    if (UserEntity.sharedUser == nil) {
        [Toast showWithText:@"请先登录" inView:self];
        return;
    }
    
    PostCommentView *view = [PostCommentView show];
    
    if (self.reply_to_cid) {
        view.reply_to_cid = self.reply_to_cid;
    }else{
        view.reply_to_cid = model[@"comment_id"];
    }
    view.reply_to_uid = model[@"user_id"];
    
    NSDictionary *user_dic = model[@"shop"] ? : model[@"user"];
    view.reply_to_nickname = user_dic[@"nickname"] ? : user_dic[@"shop_name"];
    view.moment_id = self.moment_id;
}

-(void)show_reply_list:(UIButton *)sender{ //查看->回复列表
    
    NSInteger row = sender.tag;
    NSDictionary *item = self.data_array[row];
    
    CommentListView *view = [[UINib nibWithNibName:@"CommentListView" bundle:Nil] instantiateWithOwner:nil options:nil].firstObject;
     
    view.reply_to_cid = item[@"comment_id"];
    view.moment_id = item[@"moment_id"];
    view.title_label.text = [NSString stringWithFormat:@"%@条评论",item[@"reply_total"]];
    
    [view showAnimated];
}

-(void)present{
    
    UINavigationController *navi = (id)UIApplication.sharedApplication.keyWindow.rootViewController;
    UIViewController *topVC = navi.visibleViewController; //UITabBarController
    [topVC.view addSubview:self];
    
    CGFloat height = self.main_view.frame.size.height;
    self.main_view.transform = CGAffineTransformMakeTranslation(0, height);
     
    [UIView animateWithDuration:0.2 animations:^{
        self.main_view.transform = CGAffineTransformIdentity;
        self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.75];
    } completion:nil];
}

-(void)dismiss{
    
    CGFloat height = self.main_view.frame.size.height;
    
    [UIView animateWithDuration:0.2 animations:^{
        
        self.main_view.transform = CGAffineTransformMakeTranslation(0, height);
        self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.15];
        
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}
    
-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
    self.scrollViewDragging = YES;
}

-(void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate{
    self.scrollViewDragging = NO;
}

#pragma mark -- delegate
-(void)handlePan:(UIPanGestureRecognizer *)gesture{
    
    if (self.tableview.contentOffset.y > 0 && self.scrollViewDragging) {
        [gesture setTranslation:CGPointZero inView:self];
        return;
    }
    if (gesture.state == UIGestureRecognizerStateBegan) {
        
        self.beginPoint = self.main_view.frame.origin;
        
    }else if (gesture.state == UIGestureRecognizerStateChanged) {
        self.tableview.scrollEnabled = NO;
        
        CGPoint translation = [gesture translationInView:self];
        
        CGRect frame = self.main_view.frame;
        
        CGFloat y = frame.origin.y + translation.y;
        
        if (y < self.beginPoint.y) {
            y = self.beginPoint.y;
        }
        
        frame.origin.y = y;
        
        self.main_view.frame = frame;
         
        [gesture setTranslation:CGPointZero inView:self];

    }else{
         
        self.tableview.scrollEnabled = YES;
        
        CGPoint velocity = [gesture velocityInView:self];
        
        CGRect frame = self.main_view.frame;
        
        if (velocity.y > 1000 || frame.origin.y - self.beginPoint.y > 200) {
            [self gestureSuccess];
        }else{
            [self gestureFail];
        }
    }
}

-(void)handleLongPress:(UIGestureRecognizer *)gesture{
    
    if (gesture.state == UIGestureRecognizerStateBegan) {
         
        CGPoint location = [gesture locationInView:self.tableview];
        NSIndexPath *index = [self.tableview indexPathForRowAtPoint:location];
           
        CGRect rect = [self.tableview rectForFooterInSection:index.section];
        
        if (index == nil || CGRectContainsPoint(rect, location)) {
            return;
        }
        
        NSDictionary *dic = self.data_array[index.section];
        
        [[[UIImpactFeedbackGenerator alloc]initWithStyle:(UIImpactFeedbackStyleLight)] impactOccurred];
        UIAlertController *vc = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:(UIAlertControllerStyleActionSheet)];
        
        [vc addAction:[UIAlertAction actionWithTitle:@"复制" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
            UIPasteboard.generalPasteboard.string = dic[@"comment"];
            [Toast showWithText:@"复制成功" inView:self];
        }]];
        
        if ([UserEntity.sharedUser.user_id isEqualToString:dic[@"user_id"]]) {
            
            [vc addAction:[UIAlertAction actionWithTitle:@"删除" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
                
                [HttpClient POST:@"moment/delete_comment" parameters:@{@"comment_id":dic[@"id"]} success:^(id  _Nonnull json) {
                    
                    [self.data_array removeObject:dic];
                    [self.tableview reloadData];
                } failure:^(NSError * _Nonnull error) {
                    
                }];
            }]];
        }else{
            [vc addAction:[UIAlertAction actionWithTitle:@"私信" style:(UIAlertActionStyleDefault) handler:^(UIAlertAction * _Nonnull action) {
                
                ChatViewController *vc = [[ChatViewController alloc]init];
                vc.receiver_id = dic[@"user_id"];
                vc.receiver_name = dic[@"nickname"];
                vc.receiver_avatar = dic[@"avatar_image"][@"image_url_small"];
                 
                UINavigationController *navi = (id)UIApplication.sharedApplication.keyWindow.rootViewController;
                [navi pushViewController:vc animated:YES];;
            }]];
            
            [vc addAction:[UIAlertAction actionWithTitle:@"举报" style:(UIAlertActionStyleDestructive) handler:^(UIAlertAction * _Nonnull action) {
                
                ReportFeedbackController *vc = [[ReportFeedbackController alloc]init];
                UINavigationController *navi = (id)UIApplication.sharedApplication.keyWindow.rootViewController;
                [navi pushViewController:vc animated:YES];;
            }]];
        }
        
        [vc addAction:[UIAlertAction actionWithTitle:@"取消" style:(UIAlertActionStyleCancel) handler:nil]];
        [UIApplication.sharedApplication.keyWindow.rootViewController presentViewController:vc animated:YES completion:nil];
    }
}

-(BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer{
    return YES;
}

-(void)gestureSuccess{
    CGRect frame = self.main_view.frame;
    frame.origin.y = self.main_view.frame.size.height + self.beginPoint.y;
    
    [UIView animateWithDuration:0.20 animations:^{
        self.main_view.frame = frame;
        self.backgroundColor = [UIColor clearColor];
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

-(void)gestureFail{
    CGRect frame = self.main_view.frame;
    frame.origin.y = self.beginPoint.y;
    
    [UIView animateWithDuration:0.2 animations:^{
        self.main_view.frame = frame;
    }];
}

- (IBAction)close_clicked:(id)sender {
    [self dismiss];
}
 
- (IBAction)post_comment:(UIButton *)sender {
    
    sender.highlighted = NO;
    sender.adjustsImageWhenHighlighted = NO;
    
    
    PostCommentView *view = [PostCommentView show];
    view.moment_id = self.moment_id;
    view.reply_to_cid = self.reply_to_cid;
     
    view.inputted_content = self.inputted_label.text;
    
    view.inputtedBlock = ^(NSString * _Nonnull inputted_text) {
        
        NSString *title = @"";
        if (inputted_text.length == 0) {
            title = @"发表评论";
        }
        
        self.inputted_label.text = inputted_text;
        
        sender.titleLabel.text = title;
        [sender setTitle:title forState:(UIControlStateNormal)];
    };
    
    view.completionBlock = ^(NSDictionary * _Nonnull comment_dic) {
        if ([comment_dic isKindOfClass:[NSDictionary class]]) {
            [self.data_array insertObject:comment_dic atIndex:0];
            [self.tableview reloadData];
        }
    };
}
 
-(void)showAnimated{
    [self present];
}

-(NSMutableArray *)data_array{
    if (_data_array == nil) {
        _data_array = [NSMutableArray new];
    }
    return _data_array;
}
@end
