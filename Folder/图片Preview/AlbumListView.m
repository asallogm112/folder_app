//
//  AlbumListView.m
//  Nearby
//
//  Created by chen on 2020/3/11.
//  Copyright © 2020 CJ. All rights reserved.
//

#import "AlbumListView.h"
#import "AlbumListCell.h" 

@interface AlbumListView ()<UITableViewDataSource,UITableViewDelegate>

@property (weak, nonatomic) IBOutlet UIVisualEffectView *mainView;
@property (weak, nonatomic) IBOutlet UITableView *tableview;

@end

@implementation AlbumListView

-(void)awakeFromNib{
    [super awakeFromNib];
    
    [self.tableview registerNib:[UINib nibWithNibName:@"AlbumListCell" bundle:nil] forCellReuseIdentifier:@"AlbumListCell"];
}

-(void)setDataSource:(NSArray *)dataSource{
    _dataSource = dataSource;
    [self.tableview reloadData];
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 60;
}

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.dataSource.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    AlbumListCell *cell=[tableView dequeueReusableCellWithIdentifier:@"AlbumListCell" forIndexPath:indexPath];
    
    AssetAlbumModel *album = self.dataSource[indexPath.row];
    
    cell.album = album;
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    AssetAlbumModel *model = self.dataSource[indexPath.row];
    if (self.albumDidSelect) {
        self.albumDidSelect(model);
    }
    [self hideAnimated];
}

-(void)showAnimated{
     
    CGRect frame = self.frame;
    
    self.alpha = 0;
    self.transform = CGAffineTransformMakeTranslation(0, -frame.size.height);
    
    [UIView animateWithDuration:0.2 animations:^{
        self.transform = CGAffineTransformIdentity;
        self.alpha=1;
    } completion:^(BOOL finished) {
        self.isShown = YES;
    }];
}

-(void)hideAnimated{
    self.transform = CGAffineTransformIdentity;
    [UIView animateWithDuration:0.2 delay:0 options:UIViewAnimationOptionCurveEaseInOut animations:^{
        self.transform = CGAffineTransformMakeTranslation(0, -200);
    } completion:^(BOOL finished) {
        self.isShown = NO;
        [self removeFromSuperview];
        self.transform = CGAffineTransformIdentity;
    }];
}
 
@end
