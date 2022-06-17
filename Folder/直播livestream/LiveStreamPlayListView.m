//
//  LiveStreamPlayListView.m
//  Folder
//
//  Created by chen on 2022/6/14.
//  Copyright © 2022 CJ. All rights reserved.
//

#import "LiveStreamPlayListView.h"
#import "LiveStreamPlayListCell.h"

@interface LiveStreamPlayListView ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UITableView *tableview;

@end

@implementation LiveStreamPlayListView

-(void)awakeFromNib{
    [super awakeFromNib];
    
    self.frame = UIScreen.mainScreen.bounds;
    
    [self.tableview registerNib:[UINib nibWithNibName:@"LiveStreamPlayListCell" bundle:nil] forCellReuseIdentifier:@"LiveStreamPlayListCell"];
    
    self.tableview.estimatedRowHeight = self.frame.size.height;
    self.tableview.rowHeight = self.frame.size.height;
    
    UIApplication.sharedApplication.statusBarStyle = UIStatusBarStyleLightContent;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.stream_list.count;
}

-(void)tableView:(UITableView *)tableView willDisplayCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath{
    
    LiveStreamPlayListCell *playCell = (LiveStreamPlayListCell *)cell;

    if (indexPath.row == 0) {
        playCell.player = self.player;
    }
    [playCell mutePlaying];
}

-(void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView{
    
    NSArray *cells = [self.tableview visibleCells];
    
    LiveStreamPlayListCell *playCell = cells[0];
    
    [playCell soundPlaying];
}

-(void)tableView:(UITableView *)tableView didEndDisplayingCell:(UITableViewCell *)cell forRowAtIndexPath:(NSIndexPath *)indexPath{

    LiveStreamPlayListCell *playCell = (LiveStreamPlayListCell *)cell;
    [playCell stopPlaying];
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    NSDictionary *dic = self.stream_list[indexPath.row];
    LiveStreamPlayListCell *cell = [tableView dequeueReusableCellWithIdentifier:@"LiveStreamPlayListCell"];
    
    cell.dic = dic;
    return cell;
}

-(void)showAnimated{
    
    [UIApplication.sharedApplication.keyWindow addSubview:self];
    
    self.player.view.frame = _originFrame;
    
    self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.2];
    
    CGSize size = _player.naturalSize;
    CGFloat width = self.frame.size.width;
    CGFloat height = width / size.width * size.height;
    
    [UIView animateWithDuration:0.25 animations:^{
        
        self.backgroundColor = [UIColor colorWithWhite:0 alpha:1];
        self.player.view.frame = CGRectMake(0, self.frame.size.height/2 - height/2, width, height);
    }];
}

-(IBAction)hideAnimated:(id)sender{
    
    UIApplication.sharedApplication.statusBarStyle = UIStatusBarStyleDefault;
    self.tableview.hidden = YES;
    CGFloat width = self.frame.size.width;
    CGFloat height = width / _originFrame.size.width * _originFrame.size.height;
    
    self.player.view.frame = CGRectMake(0, self.frame.size.height/2 - height/2, width, height);
    [self addSubview:self.player.view];
    
    [UIView animateWithDuration:0.25 animations:^{
        
        self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.1];
        
        self.player.view.frame = self.originFrame;
        
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
        if (self.completion) {
            self.completion();
        }
    }];
}

@end
