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

@property (weak, nonatomic) IBOutlet UIView *main_view;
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

-(NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.dataSource.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    
    AlbumListCell *cell=[tableView dequeueReusableCellWithIdentifier:@"AlbumListCell" forIndexPath:indexPath];
    
    AssetAlbumModel *album = self.dataSource[indexPath.row];
    
    [cell fill_view:album];
    
    return cell;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
    AssetAlbumModel *album = self.dataSource[indexPath.row];
    
    if (self.albumDidSelect) {
        self.albumDidSelect(album);
    }
    [self hideAnimated];
}

-(void)showAnimated{
     
    CGRect frame = self.tableview.frame;
    
    self.tableview.transform = CGAffineTransformMakeTranslation(0, - frame.size.height);
    
    self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0];

    [UIView animateWithDuration:0.2 animations:^{
        
        self.tableview.transform = CGAffineTransformIdentity;
        
        self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.75];
        
    } completion:^(BOOL finished) {
        self.isShowing = YES;
    }];
}

-(IBAction)hideAnimated:(id)sender{
    
    self.tableview.transform = CGAffineTransformIdentity;
    
    [UIView animateWithDuration:0.2 delay:0 options:UIViewAnimationOptionCurveEaseInOut animations:^{
        
        self.tableview.transform = CGAffineTransformMakeTranslation(0, - self.tableview.frame.size.height);
        self.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0];

    } completion:^(BOOL finished) {
        
        self.isShowing = NO;
        [self removeFromSuperview];
        self.tableview.transform = CGAffineTransformIdentity;
    }];
}

-(void)hideAnimated{
    [self hideAnimated:nil];
}
@end
